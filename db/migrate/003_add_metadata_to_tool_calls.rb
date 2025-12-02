class AddMetadataToToolCalls < ActiveRecord::Migration[7.1]
  def change
    add_column :tool_calls, :metadata, :json, default: {}
  end
end
