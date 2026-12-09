class Ghq < Formula
  desc "Remote repository management made easy"
  homepage "https://github.com/solarmicrobe/ghq"
  version "1.12.0+ignore-host.symlink.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink.1/ghq_darwin_arm64.zip"
      sha256 "e39c884f594544f7ad468af0f2454418c07f1c2a1de8ee57162ab60c866ac4b0"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink.1/ghq_darwin_amd64.zip"
      sha256 "e14b950ba81b22fcc995dfda94c8223e04e36ef008af798a7fdfae800e92dbd1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink.1/ghq_linux_arm64.zip"
      sha256 "2e2f49a39e1fffe0d4dd7ed6712825806820eac6cc2f8e2ce19051a471cf7d4f"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink.1/ghq_linux_amd64.zip"
      sha256 "278f8185e0b5d4b9aa2d99968a69449e902e7891a9731d86a44c549f8038fb17"
    end
  end

  link_overwrite "bin/ghq", "etc/bash_completion.d/_ghq", "share/zsh/site-functions/_ghq"

  def install
    bin.install "ghq"
    bash_completion.install "misc/bash/_ghq"
    zsh_completion.install "misc/zsh/_ghq"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ghq --version")
  end
end
