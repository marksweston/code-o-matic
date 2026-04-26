# frozen_string_literal: true

require "json"
require "ruby_llm/tool"

module Tools
  class WorkbenchState < RubyLLM::Tool
    description <<~DESCRIPTION
      Inspect the current chat's workbench state without executing Ruby code.

      Use this when you want a compact summary of the current workbench: whether it exists, replay status or replay errors, saved artifact names, notebook size, and currently defined local variables.

      This is especially useful after `/resume`, before deciding whether to reuse existing workbench state, when checking whether an artifact already exists, or when debugging what the workbench already knows.
      Prefer this over rediscovering workbench state by printing locals, artifact names, or other inventory data through `workbench` stdout.

      Use this tool for orientation, not for content retrieval. If you need the contents of a file, artifact, or computed value, inspect it from Ruby inside `workbench`.
    DESCRIPTION

    def initialize(chat:)
      @chat = chat
    end

    def execute
      JSON.pretty_generate(Codeomatic::Workbench::Manager.state_for(chat: @chat))
    rescue StandardError => e
      JSON.pretty_generate(error: "#{e.class}: #{e.message}")
    end
  end
end
