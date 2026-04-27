# frozen_string_literal: true

module Codeomatic
  class WorkbenchEvent < ActiveRecord::Base
    self.table_name = "workbench_events"

    belongs_to :session,
               class_name: "Codeomatic::WorkbenchSession",
               foreign_key: :workbench_session_id

    has_many :sub_llm_calls,
             class_name: "Codeomatic::WorkbenchSubLLMCall",
             foreign_key: :workbench_event_id,
             dependent: :destroy

    validates :position, presence: true
    validates :code, presence: true
    validates :status, presence: true
  end
end
