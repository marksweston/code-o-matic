# frozen_string_literal: true

class Chat < ActiveRecord::Base
  # Adds ask/ask_stream/... and auto-persists messages & tool calls
  include RubyLLM::ActiveRecord::ActsAs

  acts_as_chat  # defaults: Message, ToolCall classes

  def context_messages_for_llm(messages = messages_association.to_a)
    Codeomatic::ContextPolicy.select_messages(
      messages,
      policy: context_policy_name,
      turn_limit: context_turn_limit
    )
  end

  def context_policy_name
    Codeomatic::ContextPolicy.default_policy
  end

  def context_turn_limit
    Codeomatic::ContextPolicy.default_turn_limit
  end

  private

  # This is the main seam where persisted history becomes the prompt context
  # for the next LLM call. RubyLLM's to_llm implementation calls this before
  # rebuilding the in-memory chat history for each completion.
  def order_messages_for_llm(messages)
    context_messages_for_llm(messages)
  end
end
