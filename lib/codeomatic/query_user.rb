# frozen_string_literal: true

require "ruby_llm/tool"

module Tools
  class QueryUser < RubyLLM::Tool
    description <<~DESCRIPTION
      Pauses execution to ask the user a clarifying question. Use only when you cannot proceed without more information or a decision.
    DESCRIPTION
    param :question, desc: "The question to ask the user"

    def execute(question:)
      puts question
      user_response = Readline.readline("> ", true)
      return user_response
    end
  end
end
