# Issuerd Homebrew Tap

Install the latest stable Issuerd release on macOS or Linux:

```bash
brew tap issuerd/tap
brew install issuerd
issuerd --version
```

The formula installs the upstream release archives published at https://github.com/issuerd/issuerd/releases and their examples, license, and notices. No source build is required.

The included example configuration and demo credentials are for local evaluation only. Generate new secrets and configure TLS before exposing Issuerd to other users.

## Updates

A scheduled GitHub Actions workflow checks the latest stable release every three hours. It updates the version and all four platform URLs/hashes from the upstream `SHA256SUMS.txt` and commits only when they changed. The workflow uses the repository-scoped `GITHUB_TOKEN` with `contents: write` and no additional secrets.

GitHub API requests use that token only for `api.github.com`; release downloads never receive it. Rate-limit responses (HTTP 403 with a rate-limit message or HTTP 429) are retried up to four times with `Retry-After`, `X-RateLimit-Reset`, or exponential backoff. Other errors fail immediately, and exhausting retries keeps the workflow failed instead of hiding a real outage.
