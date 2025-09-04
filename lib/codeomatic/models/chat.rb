class Chat < ActiveRecord::Base
  # Adds ask/ask_stream/... and auto-persists messages & tool calls
  include RubyLLM::ActiveRecord::ActsAs

  acts_as_chat  # defaults: Message, ToolCall classes
end
