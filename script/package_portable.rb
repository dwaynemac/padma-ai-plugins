# frozen_string_literal: true

require "fileutils"
require "json"
require "tmpdir"

root = File.expand_path("..", __dir__)
output = File.join(root, "output", "portable")
FileUtils.mkdir_p(output)

Dir.chdir(root) do
  Dir.glob("portable/*/plugin.json").each do |manifest|
    metadata = File.dirname(manifest)
    name = File.basename(metadata)
    version = JSON.parse(File.read(manifest)).fetch("version")
    archive = File.join(output, "#{name}-#{version}.zip")

    Dir.mktmpdir("build-", output) do |tmp|
      zip = File.join(tmp, "package.zip")
      system("zip", "-qX", zip, "plugin.json", "mcp.json", chdir: metadata, exception: true)
      Dir.chdir("plugins/#{name}") do
        files = Dir.glob(%w[skills/**/*.md skills/**/agents/openai.yaml assets/*.png])
        system("zip", "-qX", zip, *files, exception: true)
      end
      File.rename(zip, archive)
      puts archive

      # OpenAI requires server extensions that the Agent Plugins 1.0 schema rejects.
      auth = File.join(metadata, "openai-auth.json")
      next unless File.file?(auth)

      mcp = JSON.parse(File.read(File.join(metadata, "mcp.json")))
      server = mcp.fetch("mcpServers").fetch(name)
      server["extensions"] = {"com.openai" => {"auth" => JSON.parse(File.read(auth))}}
      File.write(File.join(tmp, "mcp.json"), JSON.pretty_generate(mcp) + "\n")
      FileUtils.cp(archive, zip)
      system("zip", "-qX", zip, "mcp.json", chdir: tmp, exception: true)
      openai = File.join(output, "#{name}-#{version}-openai.zip")
      File.rename(zip, openai)
      puts openai
    end
  end
end
