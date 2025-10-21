class Model < ActiveRecord::Base
  include RubyLLM::ActiveRecord::ActsAs

  acts_as_model
end
