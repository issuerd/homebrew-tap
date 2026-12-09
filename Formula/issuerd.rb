class Issuerd < Formula
  desc "Fast, Keycloak-compatible IAM with DPoP and CIBA"
  homepage "https://issuerd.org"
  version "0.3.1"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "openssl@3"

  on_macos do
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.3.1/issuerd_0.3.1_macos_arm64.tar.gz"
      sha256 "f4081bbb7fa40cab0be13de79bc21e304e68f3a13fa0bc709fa2954d4c6e267f"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.3.1/issuerd_0.3.1_macos_amd64.tar.gz"
      sha256 "40c26477c26c96cb7af29ec8cdae541f81b9be02f4c5d8455ef6478ae676c723"
    end
  end

  on_linux do
    depends_on "krb5"
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.3.1/issuerd_0.3.1_linux_arm64.tar.gz"
      sha256 "bcc1ec7d2e36517c69a4bc9ddeeeb1d9f987077f94f9f9a566fe845a3ffd8f32"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.3.1/issuerd_0.3.1_linux_amd64.tar.gz"
      sha256 "ef94e95382e0c73c262a4e681b0fb2f09a87a8d3f09163c95fab793a93579bcc"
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
