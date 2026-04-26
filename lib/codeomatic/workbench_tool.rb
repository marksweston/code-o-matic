# frozen_string_literal: true

require "json"
require "ruby_llm/tool"

module Tools
  class Workbench < RubyLLM::Tool
    description <<~DESCRIPTION
      Execute Ruby code inside a persistent workbench for the current chat.

      The workbench is a long-lived Ruby environment for this chat. State persists across calls and is restored on `/resume` by best-effort replay.

      Use this tool when you want to solve a problem by writing Ruby: inspect `context`, read and analyze many files, transform data, test hypotheses, keep large intermediate state out of chat history, store durable artifacts, or call `sub_llm(...)`.

      `sub_llm(prompt, context: nil)` is available only inside the Ruby code you run in this workbench. It is not a separate top-level tool. Build a compact context slice from real files, artifacts, or Ruby variables, then call it from within the workbench.

      Typical loop:
      1. Start with a small probe such as `context.to_h` or `context.last_user_message`
      2. Write small Ruby snippets to gather evidence or build helper state
      3. Read large sources into variables or artifacts instead of printing them
      4. Keep bulky data in variables or artifacts with `artifact_set`
      5. Use `sub_llm(prompt, context: slice)` for focused recursive analysis
      6. Return concise conclusions to chat instead of raw dumps

      For broad audits or multi-lens reviews, split the task into focused subproblems. Prepare exact source-backed slices and use `sub_llm(...)` where that will improve accuracy.

      Prefer source-faithful analysis. If you need to critique or compare code, read the actual files into Ruby values and work from those exact values. Do not reconstruct long code excerpts, prompt text, or API details from memory when you can inspect the real source.
      Do not treat a failed pattern search as evidence that a method, parameter, or DSL field is missing. Inspect the saved source directly before making that claim.
      Do not use stdout as a storage channel. Unless the user explicitly asks to see raw source, avoid printing full files, full prompts, long directory listings, artifact bodies, or other large raw data.
      When `sub_llm` returns analysis, keep the full result in a Ruby value or artifact and print only a short summary unless the user explicitly asked for the full recursive output.
      If a review claim depends on a specific detail, reopen the source or inspect the saved artifact before making the claim.

      After using this tool, deliver your conclusions in the normal chat response. Do not assume workbench output itself is the final user-facing answer.

      This tool returns a compact preview of stdout, the final Ruby result, replay status, and artifact names. Large values should stay in workbench variables or artifacts, and stdout should be used only for short summaries or checkpoints.
    DESCRIPTION
    param :code, desc: "Ruby code to execute in the current chat's persistent workbench"

    def initialize(chat:)
      @chat = chat
    end

    def execute(code:)
      JSON.pretty_generate(Codeomatic::Workbench::Manager.evaluate(chat: @chat, code: code))
    rescue StandardError => e
      JSON.pretty_generate(error: "#{e.class}: #{e.message}")
    end
  end
end
