require 'active_record'

class AddMetaToRubyLlmVectors < ActiveRecord::Migration[7.0]
  def change
    add_column :ruby_llm_vectors, :meta, :json
  end
end
