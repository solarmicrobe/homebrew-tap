class K8split < Formula
  desc "Split Kubernetes YAML streams into individual resource files"
  homepage "https://github.com/solarmicrobe/k8split"
  version "0.1.0"

  on_macos do
    on_arm do
      url "https://github.com/solarmicrobe/k8split/releases/download/v#{version}/k8split_darwin_arm64.zip"
      sha256 "09d1665fb656b20f5ef2a9ecb8ede625492c7be1024d5647818888a44fe3d2e2"
    end

    on_intel do
      url "https://github.com/solarmicrobe/k8split/releases/download/v#{version}/k8split_darwin_amd64.zip"
      sha256 "fec2ce5c82293683437a3ebe382429edebe7a6a7d632cceb280244deb710804c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/solarmicrobe/k8split/releases/download/v#{version}/k8split_linux_arm64.zip"
      sha256 "8439832bf768a30a362c45d301347b90f682933833882dac195d8c57cd77a1a3"
    end

    on_intel do
      url "https://github.com/solarmicrobe/k8split/releases/download/v#{version}/k8split_linux_amd64.zip"
      sha256 "8b002ad55914331aa2bf8fb4f07bc2db8fff2571349a93a8cf3d2e9de2f13978"
    end
  end

  def install
    bin.install "k8split"
  end

  test do
    input = "kind: Service\nmetadata: {name: demo}\n"
    pipe_output("#{bin}/k8split -o out", "#{input}---\n#{input}", 0)
    assert_match "name: demo", (testpath/"out/service-demo.yaml").read
    assert_match "name: demo", (testpath/"out/service-demo_1.yaml").read
  end
end
