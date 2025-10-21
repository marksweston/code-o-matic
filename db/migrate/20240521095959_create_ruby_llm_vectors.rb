require 'active_record'

class CreateRubyLlmVectors < ActiveRecord::Migration[7.0]
  def change
    create_table :ruby_llm_vectors do |t|
      t.text :content
      t.text :embedding
      t.string :llm_provider
      t.string :llm_model_name

      t.timestamps
    end
  end
end
