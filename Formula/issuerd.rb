class Issuerd < Formula
  desc "Fast, Keycloak-compatible IAM with DPoP and CIBA"
  homepage "https://issuerd.org"
  version "0.4.1"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "openssl@3"

  on_macos do
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.1/issuerd_0.4.1_macos_arm64.tar.gz"
      sha256 "56a4c36164ff2afdf5fb9242b7a9210caf6ce72029ccfd95c1d261042dee0a3c"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.1/issuerd_0.4.1_macos_amd64.tar.gz"
      sha256 "b3d6cd0aa1138d9c7ce6bafdd1cc0212a013333cb02a885a48279772e5a9a895"
    end
  end

  on_linux do
    depends_on "krb5"
    on_arm do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.1/issuerd_0.4.1_linux_arm64.tar.gz"
      sha256 "4daa33657a9968d1ed5044ae1fda69fb972b4a101fa77652f6d67dab3781145b"
    end
    on_intel do
      url "https://github.com/issuerd/issuerd/releases/download/v0.4.1/issuerd_0.4.1_linux_amd64.tar.gz"
      sha256 "0a90f5bc70152b8d92a133e9736fed3aaeff0e89470811c68a3f24f09d517331"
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
