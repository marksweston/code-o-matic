# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_04_20_000000) do
  create_table "chats", force: :cascade do |t|
    t.string "model_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "messages", force: :cascade do |t|
    t.integer "chat_id", null: false
    t.string "role"
    t.text "content"
    t.string "model_id"
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.integer "tool_call_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "cached_tokens"
    t.integer "cache_creation_tokens"
    t.json "content_raw"
    t.text "thinking_text"
    t.text "thinking_signature"
    t.integer "thinking_tokens"
    t.index ["chat_id"], name: "index_messages_on_chat_id"
    t.index ["tool_call_id"], name: "index_messages_on_tool_call_id"
  end

  create_table "models", force: :cascade do |t|
    t.string "model_id", null: false
    t.string "name", null: false
    t.string "provider", null: false
    t.string "family"
    t.datetime "model_created_at"
    t.integer "context_window"
    t.integer "max_output_tokens"
    t.date "knowledge_cutoff"
    t.json "modalities", default: {}
    t.json "capabilities", default: []
    t.json "pricing", default: {}
    t.json "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["family"], name: "index_models_on_family"
    t.index ["provider", "model_id"], name: "index_models_on_provider_and_model_id", unique: true
    t.index ["provider"], name: "index_models_on_provider"
  end

  create_table "ruby_llm_vectors", force: :cascade do |t|
    t.text "content"
    t.text "embedding"
    t.string "llm_provider"
    t.string "llm_model_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "meta"
  end

  create_table "tool_calls", force: :cascade do |t|
    t.integer "message_id", null: false
    t.string "tool_call_id", null: false
    t.string "name", null: false
    t.json "arguments", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "metadata", default: {}
    t.text "thought_signature"
    t.index ["message_id"], name: "index_tool_calls_on_message_id"
    t.index ["tool_call_id"], name: "index_tool_calls_on_tool_call_id"
  end

  create_table "workbench_events", force: :cascade do |t|
    t.integer "workbench_session_id", null: false
    t.integer "position", null: false
    t.text "code", null: false
    t.string "status", null: false
    t.text "stdout_preview"
    t.text "stderr_preview"
    t.text "result_preview"
    t.string "result_class"
    t.string "error_class"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["workbench_session_id", "position"], name: "index_workbench_events_on_workbench_session_id_and_position", unique: true
    t.index ["workbench_session_id"], name: "index_workbench_events_on_workbench_session_id"
  end

  create_table "workbench_sessions", force: :cascade do |t|
    t.integer "chat_id", null: false
    t.string "workspace_root", null: false
    t.json "artifacts", default: {}
    t.string "replay_status", default: "fresh", null: false
    t.text "last_replay_error"
    t.datetime "last_replayed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_workbench_sessions_on_chat_id", unique: true
  end

  create_table "workbench_sub_llm_calls", force: :cascade do |t|
    t.integer "workbench_event_id", null: false
    t.integer "call_index", null: false
    t.text "prompt", null: false
    t.text "response", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["workbench_event_id", "call_index"], name: "index_sub_llm_calls_on_event_and_index", unique: true
    t.index ["workbench_event_id"], name: "index_workbench_sub_llm_calls_on_workbench_event_id"
  end

  add_foreign_key "messages", "chats"
  add_foreign_key "tool_calls", "messages"
  add_foreign_key "workbench_events", "workbench_sessions"
  add_foreign_key "workbench_sessions", "chats"
  add_foreign_key "workbench_sub_llm_calls", "workbench_events"
end
