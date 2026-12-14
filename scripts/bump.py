#!/usr/bin/env python3
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen

REPOSITORY = "issuerd/issuerd"
FORMULA = Path("Formula/issuerd.rb")
ASSETS = {
    "macos_arm64": "macos_arm64.tar.gz",
    "macos_amd64": "macos_amd64.tar.gz",
    "linux_arm64": "linux_arm64.tar.gz",
    "linux_amd64": "linux_amd64.tar.gz",
}


MAX_ATTEMPTS = 4
MAX_RETRY_DELAY_SECS = 60.0


def retry_delay(error, attempt):
    headers = error.headers or {}
    retry_after = headers.get("Retry-After")
    if retry_after:
        try:
            return min(MAX_RETRY_DELAY_SECS, max(0.0, float(retry_after)))
        except ValueError:
            pass
    reset = headers.get("X-RateLimit-Reset")
    if reset:
        try:
            return min(MAX_RETRY_DELAY_SECS, max(0.0, float(reset) - time.time()))
        except ValueError:
            pass
    return min(MAX_RETRY_DELAY_SECS, 2.0 ** attempt)


def open_with_retries(url):
    headers = {"Accept": "application/json", "User-Agent": "issuerd-homebrew-tap/1.0"}
    if urlsplit(url).hostname == "api.github.com":
        headers["X-GitHub-Api-Version"] = "2022-11-28"
        token = os.environ.get("GITHUB_TOKEN")
        if token:
            headers["Authorization"] = f"Bearer {token}"
    for attempt in range(MAX_ATTEMPTS):
        request = Request(url, headers=headers)
        try:
            return urlopen(request, timeout=30)
        except HTTPError as error:
            body = error.read(4096).decode("utf-8", errors="replace").lower()
            error.close()
            rate_limited = error.code == 429 or (error.code == 403 and "rate limit" in body)
            if not rate_limited or attempt == MAX_ATTEMPTS - 1:
                raise
            delay = retry_delay(error, attempt)
            print(
                f"rate limited; retrying in {delay:g}s "
                f"(attempt {attempt + 2}/{MAX_ATTEMPTS})",
                file=sys.stderr,
            )
            time.sleep(delay)
    raise AssertionError("unreachable")


def get_json(url):
    with open_with_retries(url) as response:
        return json.load(response)


def get_text(url):
    with open_with_retries(url) as response:
        return response.read().decode("utf-8")


def main():
    release = get_json(f"https://api.github.com/repos/{REPOSITORY}/releases/latest")
    if release.get("draft") or release.get("prerelease"):
        raise RuntimeError("Latest release is not stable")
    tag = release["tag_name"]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise RuntimeError(f"Unexpected release tag: {tag}")
    version = tag[1:]
    assets = {asset["name"]: asset["browser_download_url"] for asset in release["assets"]}
    checksums = get_text(assets["SHA256SUMS.txt"])
    expected = {}
    for line in checksums.splitlines():
        digest, name = line.split("  ", 1)
        expected[name] = digest
    formula = FORMULA.read_text(encoding="utf-8")
    updated = re.sub(r'^  version "[^"]+"$', f'  version "{version}"', formula, count=1, flags=re.MULTILINE)
    for platform, suffix in ASSETS.items():
        asset_name = f"issuerd_{version}_{suffix}"
        if asset_name not in assets or asset_name not in expected:
            raise RuntimeError(f"Missing release asset or checksum: {asset_name}")
        pattern = rf'url "[^"]+{re.escape(platform)}\.tar\.gz"\n      sha256 "[^"]+"'
        replacement = f'url "{assets[asset_name]}"\n      sha256 "{expected[asset_name]}"'
        updated, count = re.subn(pattern, replacement, updated, count=1)
        if count != 1:
            raise RuntimeError(f"Could not update {platform} in the formula")
    if updated == formula:
        print(f"issuerd {version} is already current")
        return 0
    FORMULA.write_text(updated, encoding="utf-8")
    subprocess.run(["ruby", "-c", str(FORMULA)], check=True)
    subprocess.run(["git", "add", str(FORMULA)], check=True)
    diff = subprocess.run(["git", "diff", "--cached", "--quiet"], check=False)
    if diff.returncode == 0:
        raise RuntimeError("Formula changed but no diff was staged")
    subprocess.run(["git", "config", "user.name", "github-actions[bot]"], check=True)
    subprocess.run(["git", "config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com"], check=True)
    subprocess.run(["git", "commit", "-m", f"issuerd {version}"], check=True)
    subprocess.run(["git", "push"], check=True)
    print(f"Updated issuerd to {version}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"error: {error}", file=sys.stderr)
        raise SystemExit(1)
