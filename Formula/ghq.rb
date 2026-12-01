class Ghq < Formula
  desc "Remote repository management made easy"
  homepage "https://github.com/solarmicrobe/ghq"
  version "1.12.0+ignore-host.symlink"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink/ghq_darwin_arm64.zip"
      sha256 "a5c360bf07c065f2c51a5a6d0244ba5d75a1d7fde8a7991b22cdcc4aa7e05162"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink/ghq_darwin_amd64.zip"
      sha256 "c1e6eada57df6492fe24d37cdc22f7cf2ced80017b8842a3985eda7fd8b39270"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink/ghq_linux_arm64.zip"
      sha256 "74df681827a0f58e366419792a22c925c17669a648d04a553054133a4c4bd7fd"
    end

    on_intel do
      url "https://github.com/solarmicrobe/ghq/releases/download/v1.12.0+ignore-host.symlink/ghq_linux_amd64.zip"
      sha256 "e95912b254b3879a3f236f7a1253883c0825ba4295c83efd9e432ecaf1bf920b"
    end
  end

  conflicts_with "ghq", because: "both install a ghq binary"

  def install
    archive_dir = Dir["ghq_*"].first

    bin.install "#{archive_dir}/ghq"
    bash_completion.install "#{archive_dir}/misc/bash/_ghq"
    zsh_completion.install "#{archive_dir}/misc/zsh/_ghq"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ghq --version")
  end
end
