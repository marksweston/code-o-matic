module Prompts
  module AgentConfig
    PATHS = [
      -> { File.join(Dir.pwd, "AGENTS.md") },
      -> { File.expand_path("~/.config/code-o-matic/AGENTS.md") }
    ].freeze

    def self.load
      loaded = []
      content = PATHS.filter_map do |path_function|
        path = path_function.call
        if File.exist?(path) && File.file?(path)
          loaded << { path: path, size: File.size(path) }
          File.read(path)
        end
      end.join("\n\n---\n\n")

      puts "[AGENTS.md] Loaded #{loaded.length} file(s): #{loaded.map { |l| "#{l[:path]} (#{l[:size]}b)" }.join(', ')}" unless loaded.empty?
      content.empty? ? nil : content
    end

    def self.exists?
      PATHS.any? { |p| File.exist?(p.call) && File.file?(p.call) }
    end
  end
end
