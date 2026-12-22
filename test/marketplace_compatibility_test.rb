# frozen_string_literal: true

require "json"
require "minitest/autorun"
require "yaml"
require "tmpdir"
require "fileutils"
require "open3"

class MarketplaceCompatibilityTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  PORTABLE_PLUGINS = %w[padma-crm padma-learn padma-learn-billing learn-derose padma-money].freeze
  AGENT_PLUGIN_SCHEMA = "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json"
  AGENT_PLUGIN_MCP_SCHEMA = "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json"
  PORTABLE_MANIFEST_FIELDS = %w[
    $schema name version description author homepage repository license keywords extensions
  ].freeze

  def test_published_plugin_surfaces_are_compatible
    codex = read_json(".agents/plugins/marketplace.json")
    claude = read_json(".claude-plugin/marketplace.json")

    assert_equal "https://anthropic.com/claude-code/marketplace.schema.json",
                 claude.fetch("$schema")
    assert_equal "HARAPPA srl", claude.dig("owner", "name")
    assert_equal codex.fetch("plugins").map { |plugin| plugin.fetch("name") }.sort,
                 claude.fetch("plugins").map { |plugin| plugin.fetch("name") }.sort

    codex.fetch("plugins").each do |plugin|
      assert_equal "local", plugin.dig("source", "source")
      assert_equal "./plugins/#{plugin.fetch("name")}", plugin.dig("source", "path")
    end

    claude.fetch("plugins").each do |plugin|
      name = plugin.fetch("name")
      source = plugin.fetch("source")

      assert_equal "./plugins/#{name}", source
      assert File.directory?(File.join(ROOT, source))

      codex_manifest = read_json("plugins/#{name}/.codex-plugin/plugin.json")
      claude_manifest = read_json("plugins/#{name}/.claude-plugin/plugin.json")
      portable_manifest = read_json("#{portable_dir(name)}/plugin.json")

      assert_equal name, claude_manifest.fetch("name")
      assert_equal codex_manifest.fetch("version"), claude_manifest.fetch("version")
      assert_equal AGENT_PLUGIN_SCHEMA, portable_manifest.fetch("$schema")
      assert_equal name, portable_manifest.fetch("name")
      assert_equal codex_manifest.fetch("version"), portable_manifest.fetch("version")
      assert_empty portable_manifest.keys - PORTABLE_MANIFEST_FIELDS
      %w[name version description author homepage repository keywords].each do |field|
        assert_equal codex_manifest[field], portable_manifest[field]
      end
      assert_equal "HARAPPA srl", codex_manifest.dig("author", "name")
      assert_equal "HARAPPA srl", claude_manifest.dig("author", "name")
      assert_equal "HARAPPA srl", codex_manifest.dig("interface", "developerName")
      portable_interface = portable_manifest.dig("extensions", "com.openai", "interface")
      assert_equal "HARAPPA srl", portable_interface["developerName"] if portable_interface
      assert_equal "./skills/", claude_manifest.fetch("skills")

      assert_portable_skills(name)

      native_mcp_path = File.join(ROOT, "plugins", name, ".mcp.json")
      portable_mcp_path = File.join(ROOT, portable_dir(name), "mcp.json")

      if File.file?(native_mcp_path)
        assert_equal "./.mcp.json", claude_manifest.fetch("mcpServers")
        assert File.file?(portable_mcp_path)
        assert_portable_mcp(name)
      else
        refute claude_manifest.key?("mcpServers")
        refute File.exist?(portable_mcp_path)
      end
    end
  end

  def test_product_names_match_across_clients
    PORTABLE_PLUGINS.each do |name|
      display = {"learn-derose" => "Learn DeROSE", "padma-learn-billing" => "PADMA Learn Billing"}.fetch(name) { name.tr("-", " ").upcase }
      assert_equal display, read_json("portable/#{name}/plugin.json").dig("extensions", "com.openai", "interface", "displayName")
      assert_equal display, read_json("plugins/#{name}/.codex-plugin/plugin.json").dig("interface", "displayName")
      skill = YAML.safe_load_file(File.join(ROOT, "plugins", name, "skills", name, "agents/openai.yaml"))
      assert_equal display, skill.dig("interface", "display_name")
    end
  end

  def test_cross_product_skills_ship_with_only_their_own_server
    refute_path_exists File.join(ROOT, "plugins/padma")
    names = read_json(".agents/plugins/marketplace.json").fetch("plugins").map { |entry| entry.fetch("name") }
    refute_includes names, "padma"
    products = %w[crm learn money]
    products.each do |server|
      name = "padma-#{server}"
      refute_includes names, server
      assert_includes names, name
      servers = read_json("plugins/#{name}/.mcp.json").fetch("mcpServers")
      assert_equal [server], servers.keys
      skill = "#{server}-con-#{(products - [server]).join("-y-")}"
      dir = File.join(ROOT, "plugins", name, "skills", skill)
      assert_path_exists File.join(dir, "SKILL.md")
      metadata = YAML.safe_load_file(File.join(dir, "agents/openai.yaml"))
      tools = metadata.fetch("dependencies").fetch("tools")
      assert_equal [[server, servers.fetch(server).fetch("url")]], tools.map { |tool| tool.values_at("value", "url") }
    end
  end

  def test_native_packages_do_not_shadow_the_client_manifests
    PORTABLE_PLUGINS.each do |name|
      %w[plugin.json mcp.json].each do |file|
        refute_path_exists File.join(ROOT, "plugins", name, file)
      end
      server = read_json("plugins/#{name}/.mcp.json").fetch("mcpServers").fetch(name.delete_prefix("padma-"))
      assert_equal "http", server.fetch("type")
      assert_equal %w[type url], server.keys.sort
      assert_equal "./.mcp.json", read_json("plugins/#{name}/.codex-plugin/plugin.json").fetch("mcpServers")
    end
  end


  def test_portable_archives_contain_the_shared_skills_and_only_portable_metadata
    Dir.mktmpdir do |dir|
      FileUtils.cp_r(%w[plugins portable script].map { |path| File.join(ROOT, path) }, dir)
      assert system(RbConfig.ruby, File.join(dir, "script/package_portable.rb"), out: File::NULL)
      PORTABLE_PLUGINS.each do |name|
        version = read_json("portable/#{name}/plugin.json").fetch("version")
        zip = File.join(dir, "output/portable/#{name}-#{version}.zip")
        entries, status = Open3.capture2("unzip", "-Z1", zip)
        assert status.success?
        shared = Dir.glob("{skills,assets}/**/*", base: File.join(ROOT, "plugins", name))
                    .select { |path| File.file?(File.join(ROOT, "plugins", name, path)) }
        assert_equal (shared + %w[plugin.json mcp.json]).sort, entries.lines.map(&:chomp).sort
        manifest = read_json("portable/#{name}/plugin.json")
        assert_equal manifest, JSON.parse(IO.popen(["unzip", "-p", zip, "plugin.json"], &:read))
        next unless %w[padma-crm learn-derose].include?(name)

        openai = zip.delete_suffix(".zip") + "-openai.zip"
        assert_equal entries.lines.sort, IO.popen(["unzip", "-Z1", openai], &:readlines).sort
        mcp = read_json("portable/#{name}/mcp.json")
        assert_equal mcp, JSON.parse(IO.popen(["unzip", "-p", zip, "mcp.json"], &:read))
        if name == "padma-crm"
          manifest["name"] = "crm"
        else
          mcp["mcpServers"][name]["extensions"] = {"com.openai" => {"auth" => read_json("portable/#{name}/openai-auth.json")}}
        end
        assert_equal manifest, JSON.parse(IO.popen(["unzip", "-p", openai, "plugin.json"], &:read))
        assert_equal mcp, JSON.parse(IO.popen(["unzip", "-p", openai, "mcp.json"], &:read))
      end
    end
  end

  def test_remote_padma_plugins_declare_oauth_for_openai_hosts
    PORTABLE_PLUGINS.each do |name|
      server = read_json("portable/#{name}/mcp.json").fetch("mcpServers").fetch(name.delete_prefix("padma-"))
      auth = name == "learn-derose" ? read_json("portable/learn-derose/openai-auth.json") : server.dig("extensions", "com.openai", "auth")
      assert_equal "oauth", auth.fetch("type")
      next unless name == "padma-crm"

      client = auth.fetch("client")
      assert_equal "provided", client.fetch("mode")
      assert_match(/\A[\w-]+\z/, client.fetch("clientId"))
      assert_equal "none", client.fetch("tokenEndpointAuthMethod")
      refute client.key?("clientSecret")
      assert_equal server.fetch("url"), auth.fetch("resource")
      assert_equal "https://accounts.derose.app/oauth/authorize", auth.fetch("authorizationUrl")
      assert_equal "https://accounts.derose.app/oauth/token", auth.fetch("tokenUrl")
    end
  end

  def test_billing_has_a_separate_authorization_and_server
    name = "padma-learn-billing"
    catalog = read_json(".agents/plugins/marketplace.json")
    entry = catalog.fetch("plugins").find { |plugin| plugin.fetch("name") == name }
    assert_equal "ON_INSTALL", entry.dig("policy", "authentication")
    servers = read_json("plugins/#{name}/.mcp.json").fetch("mcpServers")
    assert_equal ["learn-billing"], servers.keys
    url = "https://learn.derose.app/mcp/billing"
    assert_equal url, servers.dig("learn-billing", "url")
    skill = YAML.safe_load_file(File.join(ROOT, "plugins", name, "skills", name, "agents/openai.yaml"))
    tools = skill.fetch("dependencies").fetch("tools")
    assert_equal [["learn-billing", "streamable_http", url]], tools.map { |tool| tool.values_at("value", "transport", "url") }
    assert_equal "https://learn.derose.app/mcp/teaching", read_json("plugins/padma-learn/.mcp.json").dig("mcpServers", "learn", "url")
  end

  def test_learn_derose_uses_only_the_student_server_and_booking_permissions
    origin = "https://learn.derose.app"
    servers = read_json("portable/learn-derose/mcp.json").fetch("mcpServers")
    assert_equal ["learn-derose"], servers.keys
    server = servers.fetch("learn-derose")
    assert_equal "#{origin}/mcp/student", server.fetch("url")
    assert_equal %w[type url], server.keys.sort
    auth = read_json("portable/learn-derose/openai-auth.json")
    assert_equal server.fetch("url"), auth.fetch("resource")
    assert_equal "#{origin}/oauth/authorize", auth.fetch("authorizationUrl")
    assert_equal "#{origin}/oauth/token", auth.fetch("tokenUrl")
    assert_equal %w[bookings:read bookings:write], auth.fetch("baseScopes")
    client = auth.fetch("client")
    assert_equal "provided", client.fetch("mode")
    assert_match(/\A[\w-]+\z/, client.fetch("clientId"))
    assert_equal "none", client.fetch("tokenEndpointAuthMethod")
    refute client.key?("clientSecret")

    skill = YAML.safe_load_file(File.join(ROOT, "plugins/learn-derose/skills/learn-derose/agents/openai.yaml"))
    tool = skill.fetch("dependencies").fetch("tools").fetch(0)
    assert_equal servers.keys.first, tool.fetch("value")
    assert_equal server.fetch("url"), tool.fetch("url")
    metadata = read_json("portable/learn-derose/plugin.json").dig("extensions", "com.openai")
    codex = read_json("plugins/learn-derose/.codex-plugin/plugin.json")
    assert_equal metadata, codex.dig("extensions", "com.openai").merge("interface" => codex.fetch("interface"))
    cases = metadata.dig("review", "test_cases")
    assert_equal 5, cases.fetch("positive").length
    assert_equal 3, cases.fetch("negative").length
    # The review portal displays description as the scenario, without prompt.
    cases.values.flatten.each { |scenario| assert_equal scenario.fetch("prompt"), scenario.fetch("description") }
    tools = cases.fetch("positive").flat_map { |item| item.fetch("tools_triggered").split(", ") }
    assert_equal %w[book_class cancel_my_booking get_my_booking list_classes list_my_bookings], tools.uniq.sort
  end

  def test_ebooks_mcp_uses_endpoint_discovery
    server = read_json("plugins/ebooks/mcp.json").fetch("mcpServers").fetch("ebooks")

    assert_empty server.keys - %w[type url headers]
  end

  def test_crm_review_and_publication_metadata_match_portable_package
    portable = read_json("portable/padma-crm/plugin.json").fetch("extensions").fetch("com.openai")
    codex = read_json("plugins/padma-crm/.codex-plugin/plugin.json")

    assert_equal portable.fetch("interface"), codex.fetch("interface")
    %w[review publication].each do |field|
      assert_equal portable.fetch(field), codex.fetch("extensions").fetch("com.openai").fetch(field)
    end
  end

  private

  def portable_dir(name)
    PORTABLE_PLUGINS.include?(name) ? "portable/#{name}" : "plugins/#{name}"
  end

  def read_json(path)
    JSON.parse(File.read(File.join(ROOT, path)))
  end

  def assert_portable_skills(plugin_name)
    skill_paths = Dir[File.join(ROOT, "plugins", plugin_name, "skills", "*", "SKILL.md")]

    refute_empty skill_paths

    skill_paths.each do |path|
      frontmatter = YAML.safe_load(File.read(path).split("---", 3).fetch(1))
      name = frontmatter.fetch("name")
      description = frontmatter.fetch("description")

      assert_equal File.basename(File.dirname(path)), name
      assert_match(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/, name)
      assert_operator name.length, :<=, 64
      assert_operator description.length, :>=, 1
      assert_operator description.length, :<=, 1024
    end
  end

  def assert_portable_mcp(plugin_name)
    native = read_json("plugins/#{plugin_name}/.mcp.json")
    portable = read_json("#{portable_dir(plugin_name)}/mcp.json")

    assert_equal AGENT_PLUGIN_MCP_SCHEMA, portable.fetch("$schema")
    assert_empty portable.keys - %w[$schema mcpServers]
    assert_equal native.fetch("mcpServers").keys, portable.fetch("mcpServers").keys

    portable.fetch("mcpServers").each do |name, server|
      assert_equal "streamable-http", server.fetch("type")
      assert_match(%r{\Ahttps://}, server.fetch("url"))
      assert_equal native.dig("mcpServers", name, "url"), server.fetch("url")
      assert_empty server.keys - %w[type url headers extensions]
    end
  end
end
