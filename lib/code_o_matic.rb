RubyLLM.configure do |config|
  config.gemini_api_key = ENV["GEMINI_API_KEY"]
  # config.default_model = "gemini-3-pro-preview"
  config.default_model = "gemini-3-pro-preview"
  config.log_file = "logs/ruby_llm.log"
  config.log_level = :debug
end

RubyLLM.models.refresh!
Model.refresh!
