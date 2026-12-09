class GhqLatest < Formula
  desc "Remote repository management made easy"
  homepage "https://github.com/solarmicrobe/ghq"
  version "1.12.0-dev.3.2.g985c270"
  license "MIT"

  livecheck do
    skip "Tracks integration/latest builds"
  end

  on_macos do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_darwin_arm64.zip?build=47226035068.2.985c2701ac923c9571b03933885c5bc004d6d338"
      sha256 "13a3a46a1710631ff5ef86b1f53cc38e230d482576b72aad6e894acfd5a7d778"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_darwin_amd64.zip?build=47226035068.2.985c2701ac923c9571b03933885c5bc004d6d338"
      sha256 "576138872269e089ed42b9331c8e0f0fcd0e27722d326536792363af843b3114"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_linux_arm64.zip?build=47226035068.2.985c2701ac923c9571b03933885c5bc004d6d338"
      sha256 "bccb271b87bec87d58ed8b142a27c5083a9cf10ae99dbc99d50fb54b2c304073"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/integration-latest/ghq_linux_amd64.zip?build=47226035068.2.985c2701ac923c9571b03933885c5bc004d6d338"
      sha256 "53d2c9eda702c9910cdc4b334e8e3162f6f2e7921a119b3f28250ce70e1977c7"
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
