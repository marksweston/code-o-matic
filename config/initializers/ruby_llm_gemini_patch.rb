# frozen_string_literal: true

# This initializer patches the ruby_llm gem to support Google Gemini 3 Pro's
# mandatory `thoughtSignature` for multi-step and parallel tool calls.
#
# This patch is based on ruby_llm v1.8.2 and targets the correct methods
# in the Gemini provider and ActiveRecord integration modules.

# Step 1: Add an accessor to the in-memory ToolCall representation.
module RubyLLM
  class ToolCall
    attr_accessor :thought_signature
  end
end

# Step 2: Patch the Gemini provider to READ the signature from API responses.
module GeminiToolsPatch
  # Wrap the original method to attach the signature after the ToolCall is created.
  def extract_tool_calls(data)
    tool_calls = super # Returns { id => ToolCall_instance } or nil
    return nil unless tool_calls

    # Find the signature in the raw response data.
    function_call_part = data&.dig('candidates', 0, 'content', 'parts')
                             &.find { |p| p['functionCall'] }
    signature = function_call_part&.[]('thoughtSignature')

    # Attach the signature to the in-memory object.
    if signature
      tool_calls.values.first.thought_signature = signature
    end

    tool_calls
  end
end

# Step 3: Patch the Gemini provider to WRITE the signature into API requests.
module GeminiChatPatch
  # Wrap the original method to inject the signature after the payload is built.
  def render_payload(messages, **options)
    payload = super

    # Find the corresponding message and inject the signature if it exists.
    payload[:contents].each_with_index do |content_part, index|
      message = messages[index]
      next unless message.role == :assistant && message.tool_call?

      tool_call = message.tool_calls.values.first
      if tool_call&.thought_signature
        function_call_part = content_part[:parts].find { |p| p.key?(:functionCall) }
        if function_call_part
          function_call_part[:thoughtSignature] = tool_call.thought_signature
        end
      end
    end

    payload
  end
end

# Step 4: Patch ActiveRecord persistence to SAVE the signature to the database.
module ActiveRecordSignaturePersistencePatch
  def persist_tool_calls(tool_calls)
    tool_calls.each_value do |tool_call|
      attributes = tool_call.to_h
      attributes[:tool_call_id] = attributes.delete(:id)
      if tool_call.thought_signature
        attributes[:metadata] ||= {}
        attributes[:metadata][:thought_signature] = tool_call.thought_signature
      end
      @message.tool_calls_association.create!(**attributes)
    end
  end
end

# Step 5: Patch ActiveRecord rehydration to LOAD the signature from the database.
module ActiveRecordSignatureRehydrationPatch
  private
  def extract_tool_calls
    tool_calls_hash = super
    self.tool_calls_association.each do |ar_tool_call|
      llm_tool_call = tool_calls_hash[ar_tool_call.tool_call_id]
      next unless llm_tool_call
      signature = ar_tool_call.metadata&.dig('thought_signature')
      llm_tool_call.thought_signature = signature if signature
    end
    tool_calls_hash
  end
end

# Apply all patches directly.
RubyLLM::Providers::Gemini::Tools.send(:prepend, GeminiToolsPatch)
RubyLLM::Providers::Gemini::Chat.send(:prepend, GeminiChatPatch)
RubyLLM::ActiveRecord::ChatMethods.prepend(ActiveRecordSignaturePersistencePatch)
RubyLLM::ActiveRecord::MessageMethods.send(:prepend, ActiveRecordSignatureRehydrationPatch)

