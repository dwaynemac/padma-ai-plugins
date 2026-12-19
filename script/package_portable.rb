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
    plugin = JSON.parse(File.read(manifest))
    version = plugin.fetch("version")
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

      auth = File.join(metadata, "openai-auth.json")
      if name == "padma-crm"
        # Keep the package name of the existing PADMA CRM listing on OpenAI.
        file = "plugin.json"
        data = plugin.merge("name" => "crm")
      elsif File.file?(auth)
        file = "mcp.json"
        data = JSON.parse(File.read(File.join(metadata, file)))
        server = data.fetch("mcpServers").fetch(name)
        server["extensions"] = {"com.openai" => {"auth" => JSON.parse(File.read(auth))}}
      else
        next
      end
      File.write(File.join(tmp, file), JSON.pretty_generate(data) + "\n")
      FileUtils.cp(archive, zip)
      system("zip", "-qX", zip, file, chdir: tmp, exception: true)
      openai = File.join(output, "#{name}-#{version}-openai.zip")
      File.rename(zip, openai)
      puts openai
    end
  end
end
