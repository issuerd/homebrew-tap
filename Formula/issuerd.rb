class Issuerd < Formula
  desc "Fast, Keycloak-compatible IAM with DPoP and CIBA"
  homepage "https://issuerd.org"
  version "0.4.0"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "openssl@3"

  on_macos do
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.0/issuerd_0.4.0_macos_arm64.tar.gz"
      sha256 "b2dc8b8f32fe40c736a1a919dba38bb1795164dd3acc1c330f0bc9d612cce282"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.0/issuerd_0.4.0_macos_amd64.tar.gz"
      sha256 "bbe7a82170ff5b38c6f803c121f84789874d62c40373f0cddab853a8ee1f64c9"
    end
  end

  on_linux do
    depends_on "krb5"
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.0/issuerd_0.4.0_linux_arm64.tar.gz"
      sha256 "973f2b0192ea921bfa98d1602c6bce370372b1966e3ad71b5d9ffb1626ca8fe0"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.0/issuerd_0.4.0_linux_amd64.tar.gz"
      sha256 "56da7c0b7f9ea9b741bcdcb905e511ffbc524b035a45f72ac7df8290e6393c92"
    end
  end

  def install
    bin.install "issuerd"
    pkgshare.install "examples"
    prefix.install "LICENSE", "NOTICE", "README.md", "CHANGELOG.md"
  end

  def caveats
    <<~EOS
      The included example configuration and demo credentials are for local
      evaluation only. Generate new secrets and configure TLS before exposing
      Issuerd to other users.
    EOS
  end

  test do
    assert_match "issuerd #{version}", shell_output("#{bin}/issuerd --version")
  end
end
