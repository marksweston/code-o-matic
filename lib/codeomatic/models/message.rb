class Message < ActiveRecord::Base
  # Adds ask/ask_stream/... and auto-persists messages & tool calls
  include RubyLLM::ActiveRecord::ActsAs

  acts_as_message  # sets role, links :chat and :tool_calls
  # Do NOT add: validates :content, presence: true
end
