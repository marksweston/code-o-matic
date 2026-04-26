# frozen_string_literal: true

module Codeomatic
  class WorkbenchEvent < ActiveRecord::Base
    self.table_name = "workbench_events"

    belongs_to :session,
               class_name: "Codeomatic::WorkbenchSession",
               foreign_key: :workbench_session_id

    validates :position, presence: true
    validates :code, presence: true
    validates :status, presence: true
  end
end
