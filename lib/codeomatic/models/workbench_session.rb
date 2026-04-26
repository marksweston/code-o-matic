# frozen_string_literal: true

module Codeomatic
  class WorkbenchSession < ActiveRecord::Base
    self.table_name = "workbench_sessions"

    belongs_to :chat
    has_many :events,
             -> { order(:position) },
             class_name: "Codeomatic::WorkbenchEvent",
             foreign_key: :workbench_session_id,
             dependent: :destroy

    validates :workspace_root, presence: true
    validates :replay_status, presence: true
  end
end
