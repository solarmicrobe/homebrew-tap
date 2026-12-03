#!/usr/bin/env ruby
# frozen_string_literal: true

require "digest"
require "fileutils"
require "json"
require "open-uri"
require "open3"

module GhqFormulaUpdate
  API = "https://api.github.com/repos/solarmicrobe/ghq"
  DOWNLOAD = "https://github.com/solarmicrobe/ghq/releases/download"
  ASSETS = %w[darwin_arm64 darwin_amd64 linux_arm64 linux_amd64].freeze
  STABLE_TAG = /\Av\d+\.\d+\.\d+(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*|-solarmicrobe\.\d+)\z/
  DEV_VERSION = /\A\d+\.\d+\.\d+-dev\.\d+\.\d+\.g[0-9a-f]{7,40}\z/

  def self.download(url)
    if url.start_with?("#{API}/") && !ENV.fetch("GH_TOKEN", "").empty?
      output, error, status = Open3.capture3("gh", "api", url)
      raise "GitHub API query failed: #{error}" unless status.success?

      return output
    end

    URI.open(url, "rb", &:read)
  end

  def self.update(tag, expected_sha = nil, root: Dir.pwd, read: method(:download))
    integration = tag == "integration-latest"
    raise ArgumentError, "invalid release tag" unless integration || STABLE_TAG.match?(tag)

    state_path = File.join(root, ".github/ghq-latest.json")
    if integration
      head = JSON.parse(read.call("#{API}/git/ref/heads/integration/latest")).fetch("object").fetch("sha")
      return nil if expected_sha && !expected_sha.empty? && expected_sha != head

      expected_sha = head if expected_sha.nil? || expected_sha.empty?
      raise "invalid integration SHA" unless /\A[0-9a-f]{40}\z/.match?(expected_sha)

      manifest_url = "#{DOWNLOAD}/#{tag}/build-info.json?sha=#{expected_sha}&t=#{Time.now.to_f}"
      metadata = JSON.parse(read.call(manifest_url))
      version = metadata.fetch("version")
      raise "invalid integration version" unless DEV_VERSION.match?(version)
      raise "integration source mismatch" unless metadata.fetch("sha") == expected_sha

      order = [metadata.fetch("run_id"), metadata.fetch("attempt")]
      raise "invalid build order" unless order.all? { |n| n.is_a?(Integer) && n.positive? }

      if File.exist?(state_path)
        previous = JSON.parse(File.read(state_path))
        return nil if (order <=> [previous.fetch("run_id"), previous.fetch("attempt")]) == -1
      end
      query = "?build=#{order.join('.')}.#{expected_sha}"
      name = "ghq-latest"
    else
      latest = JSON.parse(read.call("#{API}/releases/latest")).fetch("tag_name")
      return nil unless tag == latest

      version = tag.delete_prefix("v")
      query = ""
      name = "ghq"
    end

    urls = ASSETS.to_h { |platform| [platform, "#{DOWNLOAD}/#{tag}/ghq_#{platform}.zip#{query}"] }
    checksums = urls.transform_values { |url| Digest::SHA256.hexdigest(read.call(url)) }
    if integration
      checksums.each do |platform, digest|
        unless metadata.fetch("checksums").fetch("ghq_#{platform}.zip") == digest
          raise "archive does not match the integration manifest: #{platform}"
        end
      end
    end
    if integration && JSON.parse(read.call(manifest_url)) != metadata
      raise "integration assets changed during update; retry the dispatch"
    end

    path = "Formula/#{name}.rb"
    File.write(File.join(root, path), render(integration, version, urls, checksums))
    if integration
      FileUtils.mkdir_p(File.join(root, ".github"))
      File.write(state_path, JSON.pretty_generate(metadata) + "\n")
      FileUtils.mkdir_p(File.join(root, "Aliases"))
      alias_path = File.join(root, "Aliases/ghq@latest")
      File.symlink("../Formula/ghq-latest.rb", alias_path) unless File.symlink?(alias_path)
    end
    { "name" => name, "path" => path, "version" => version }
  end

  def self.render(integration, version, urls, checksums)
    policy = if integration
      <<~RUBY
        livecheck do
          skip "Tracks integration/latest builds"
        end

        keg_only "it shares the ghq command with the stable formula"
      RUBY
    else
      "conflicts_with \"ghq\", because: \"both install a ghq binary\"\n"
    end
    indented_policy = policy.lines.map { |line| line.strip.empty? ? "\n" : "  #{line}" }.join
    <<~RUBY
      class #{integration ? 'GhqLatest' : 'Ghq'} < Formula
        desc "Remote repository management made easy"
        homepage "https://github.com/solarmicrobe/ghq"
        version "#{version}"
        license "MIT"

      #{integration ? indented_policy + "\n" : ""}  on_macos do
          on_arm do
            url "#{urls['darwin_arm64']}"
            sha256 "#{checksums['darwin_arm64']}"
          end

          on_intel do
            url "#{urls['darwin_amd64']}"
            sha256 "#{checksums['darwin_amd64']}"
          end
        end

        on_linux do
          on_arm do
            url "#{urls['linux_arm64']}"
            sha256 "#{checksums['linux_arm64']}"
          end

          on_intel do
            url "#{urls['linux_amd64']}"
            sha256 "#{checksums['linux_amd64']}"
          end
        end

      #{integration ? "" : indented_policy + "\n"}  def install
          bin.install "ghq"
          bash_completion.install "misc/bash/_ghq"
          zsh_completion.install "misc/zsh/_ghq"
        end

        test do
          assert_match version.to_s, shell_output("\#{bin}/ghq --version")
        end
      end
    RUBY
  end
end

if $PROGRAM_NAME == __FILE__
  tag = ARGV.fetch(0) { abort "usage: #{$PROGRAM_NAME} TAG [EXPECTED_SHA]" }
  puts JSON.generate(GhqFormulaUpdate.update(tag, ARGV[1]) || { "skipped" => true })
end
