class AddWorkbenchSubLlmCalls < ActiveRecord::Migration[8.0]
  def change
    create_table :workbench_sub_llm_calls do |t|
      t.references :workbench_event, null: false, foreign_key: true
      t.integer :call_index, null: false
      t.text :prompt, null: false
      t.text :response, null: false
      t.timestamps
    end

    # Ensure unique call_index per event for ordered replay
    add_index :workbench_sub_llm_calls, [:workbench_event_id, :call_index], unique: true, name: "index_sub_llm_calls_on_event_and_index"
  end
end
