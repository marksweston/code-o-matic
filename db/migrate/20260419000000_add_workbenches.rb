class AddWorkbenches < ActiveRecord::Migration[8.0]
  def change
    create_table :workbench_sessions do |t|
      t.references :chat, null: false, foreign_key: true, index: { unique: true }
      t.string :workspace_root, null: false
      t.json :artifacts, default: {}
      t.string :replay_status, null: false, default: "fresh"
      t.text :last_replay_error
      t.datetime :last_replayed_at
      t.timestamps
    end

    create_table :workbench_events do |t|
      t.references :workbench_session, null: false, foreign_key: true
      t.integer :position, null: false
      t.text :code, null: false
      t.string :status, null: false
      t.text :stdout_preview
      t.text :stderr_preview
      t.text :result_preview
      t.string :result_class
      t.string :error_class
      t.text :error_message
      t.timestamps
    end

    add_index :workbench_events, [:workbench_session_id, :position], unique: true
  end
end
