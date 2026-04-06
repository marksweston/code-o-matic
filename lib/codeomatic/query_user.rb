# frozen_string_literal: true

require "ruby_llm/tool"

module Tools
  class QueryUser < RubyLLM::Tool
    description <<~DESCRIPTION
      Ask the user a short clarifying question and wait for their reply.

      Prefer this tool whenever the request is ambiguous, under-specified, has multiple reasonable interpretations, or depends on user intent, priorities, or trade-offs.

      Use this tool early instead of guessing, making hidden assumptions, or reasoning your way into a speculative solution. If you notice yourself filling in missing requirements, choosing between multiple valid directions, or drifting beyond the user's stated goal, stop and ask.

      Good uses:
      - unclear requirements or success criteria
      - missing environment, file, or runtime details
      - multiple implementation options with different trade-offs
      - uncertainty about whether to explore, explain, or apply changes
      - when user feedback would help keep the task aligned and focused

      Keep the question brief, concrete, and decision-oriented. Ask one question at a time when possible.
    DESCRIPTION
    param :question, desc: "The question to ask the user"

    def execute(question:)
      puts question
      user_response = Readline.readline("> ", true)
      return user_response
    end
  end
end
