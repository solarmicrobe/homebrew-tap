# frozen_string_literal: true

require "tmpdir"
require_relative "../scripts/update-ghq-formula"

def check(condition, message)
  raise message unless condition
end

sha = "a" * 40
manifest = { "version" => "1.12.0-dev.1.1.gaaaaaaa", "sha" => sha, "run_id" => 100, "attempt" => 1 }
tag = "v1.12.0+ignore-host.symlink.1"
manifest_reads = 0
changing = false
reader = lambda do |url|
  case url
  when /releases\/latest\z/ then JSON.generate("tag_name" => tag)
  when /git\/ref\/heads\// then JSON.generate("object" => { "sha" => sha })
  when /build-info\.json/
    manifest_reads += 1
    data = manifest.dup
    data["attempt"] += 1 if changing && manifest_reads.even?
    data["checksums"] = GhqFormulaUpdate::ASSETS.to_h do |platform|
      url = "#{GhqFormulaUpdate::DOWNLOAD}/integration-latest/ghq_#{platform}.zip?build=#{data['run_id']}.#{data['attempt']}.#{data['sha']}"
      ["ghq_#{platform}.zip", Digest::SHA256.hexdigest("archive bytes: #{url}")]
    end
    JSON.generate(data)
  else "archive bytes: #{url}"
  end
end

Dir.mktmpdir do |root|
  FileUtils.mkdir_p("#{root}/Formula")
  stable = GhqFormulaUpdate.update(tag, root: root, read: reader)
  check(stable["name"] == "ghq", "stable formula routing")
  stable_content = File.read("#{root}/Formula/ghq.rb")
  check(stable_content.include?('version "1.12.0+ignore-host.symlink.1"'), "stable version")
  check(!stable_content.include?("keg_only"), "stable must link normally")
  check(!stable_content.include?("conflicts_with"), "tap stable must not conflict with its own command")
  check(stable_content.include?('link_overwrite "bin/ghq", "etc/bash_completion.d/_ghq", "share/zsh/site-functions/_ghq"'), "stable command override scope")
  check(GhqFormulaUpdate.update("v1.11.2+ignore-host.symlink", root: root, read: reader).nil?, "backfill must not downgrade stable")

  latest = GhqFormulaUpdate.update("integration-latest", sha, root: root, read: reader)
  check(latest["name"] == "ghq-latest", "integration formula routing")
  content = File.read("#{root}/Formula/ghq-latest.rb")
  check(content.include?("class GhqLatest < Formula"), "valid Homebrew class")
  check(!content.include?("keg_only"), "integration must link normally")
  check(content.include?('link_overwrite "bin/ghq", "etc/bash_completion.d/_ghq", "share/zsh/site-functions/_ghq"'), "integration command override scope")
  check(content.include?("?build=100.1.#{sha}"), "cache busting")
  archive_url = "#{GhqFormulaUpdate::DOWNLOAD}/integration-latest/ghq_darwin_arm64.zip?build=100.1.#{sha}"
  check(content.include?(Digest::SHA256.hexdigest("archive bytes: #{archive_url}")), "archive SHA256")
  check(File.readlink("#{root}/Aliases/ghq@latest") == "../Formula/ghq-latest.rb", "latest alias")
  check(File.read("#{root}/Formula/ghq.rb") == stable_content, "integration must preserve stable")
  check(GhqFormulaUpdate.update("integration-latest", "b" * 40, root: root, read: reader).nil?, "stale source must be skipped")

  manifest["run_id"] = 99
  check(GhqFormulaUpdate.update("integration-latest", sha, root: root, read: reader).nil?, "older run must be skipped")
  manifest["run_id"] = 101
  manifest_reads = 0
  changing = true
  begin
    GhqFormulaUpdate.update("integration-latest", sha, root: root, read: reader)
    raise "changed manifest was accepted"
  rescue RuntimeError => e
    raise unless e.message.include?("assets changed")
  end
  check(File.read("#{root}/Formula/ghq-latest.rb") == content, "inconsistent download must not write formula")
  changing = false
  corrupt = ->(url) { url.include?(".zip") ? "wrong archive" : reader.call(url) }
  begin
    GhqFormulaUpdate.update("integration-latest", sha, root: root, read: corrupt)
    raise "mismatched archive was accepted"
  rescue RuntimeError => e
    raise unless e.message.include?("does not match")
  end
  manifest["sha"] = "c" * 40
  begin
    GhqFormulaUpdate.update("integration-latest", sha, root: root, read: reader)
    raise "wrong source was accepted"
  rescue RuntimeError => e
    raise unless e.message.include?("source mismatch")
  end
  begin
    GhqFormulaUpdate.update("../../untrusted", root: root, read: reader)
    raise "invalid tag was accepted"
  rescue ArgumentError
    # Expected: no network or filesystem writes for invalid tags.
  end
end

puts "Stable/latest routing, checksums, alias, stale events, and changing assets: passed"
