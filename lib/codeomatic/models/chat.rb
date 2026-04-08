# frozen_string_literal: true

class Chat < ActiveRecord::Base
  # Adds ask/ask_stream/... and auto-persists messages & tool calls
  include RubyLLM::ActiveRecord::ActsAs

  acts_as_chat  # defaults: Message, ToolCall classes

  # This is the main seam where persisted history becomes the prompt context
  # for the next LLM call. Override this policy per app/chat as needed.
  def to_llm
    model_record = model_association
    @chat ||= (context || RubyLLM).chat(
      model: model_record.model_id,
      provider: model_record.provider.to_sym,
      assume_model_exists: assume_model_exists || false
    )
    @chat.reset_messages!

    context_messages_for_llm.each do |message|
      @chat.add_message(message.to_llm)
    end
    reapply_runtime_instructions(@chat)

    setup_persistence_callbacks
  end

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
end
