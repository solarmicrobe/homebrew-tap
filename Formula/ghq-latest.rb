class GhqLatest < Formula
  desc "Remote repository management made easy"
  homepage "https://github.com/solarmicrobe/ghq"
  version "1.12.0-dev.2.1.g8657a3c"
  license "MIT"

  livecheck do
    skip "Tracks integration/latest builds"
  end

  keg_only "it shares the ghq command with the stable formula"

  on_macos do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_darwin_arm64.zip?build=47224539858.1.8657a3c026e8dacc90a7414f3fe0ad50bc68e8ef"
      sha256 "159f26684b82228859f2b0cb6dae69e58a469c0116976cee9b29a362da18c1a6"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_darwin_amd64.zip?build=47224539858.1.8657a3c026e8dacc90a7414f3fe0ad50bc68e8ef"
      sha256 "35e18bbc10f7c45ed85c0c6a3f74a281030dcb62db8bb6bbbfa7d02e3bf3c78b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_linux_arm64.zip?build=47224539858.1.8657a3c026e8dacc90a7414f3fe0ad50bc68e8ef"
      sha256 "e935d832dd09a6e9526c7e4c4ca5434d582254fa4d6db8e053d20397d464048a"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_linux_amd64.zip?build=47224539858.1.8657a3c026e8dacc90a7414f3fe0ad50bc68e8ef"
      sha256 "a9b264c2b10e6581560893d6b4f2f46acb546aa9aa61304eacb47048fe9058b9"
    end
  end

  def install
    bin.install "ghq"
    bash_completion.install "misc/bash/_ghq"
    zsh_completion.install "misc/zsh/_ghq"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ghq --version")
  end
end
