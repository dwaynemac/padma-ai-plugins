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
    end
    puts archive
  end
end
