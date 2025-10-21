RubyLLM.configure do |config|
  config.gemini_api_key = ENV["GEMINI_API_KEY"]
  config.default_model = "gemini-2.5-pro"
  config.log_file = "logs/ruby_llm.log"
  config.log_level = :debug
end

RubyLLM.models.refresh!
Model.refresh!

Agent.new.run
