require "ruby_llm"
require 'pry'

RubyLLM.models.refresh!

RubyLLM.configure do |config|
  config.gemini_api_key = ENV["GEMINI_API_KEY"]
  config.default_model = "gemini-2.5-pro"
end

Agent.new.run
