# frozen_string_literal: true

module Codeomatic
  class WorkbenchSubLLMCall < ActiveRecord::Base
    self.table_name = "workbench_sub_llm_calls"

    belongs_to :workbench_event,
               class_name: "Codeomatic::WorkbenchEvent",
               foreign_key: :workbench_event_id

    validates :call_index, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
    validates :prompt, presence: true
    validates :response, presence: true

    # Ensure unique call_index per event (DB enforces, but also validate here)
    validates :call_index, uniqueness: { scope: :workbench_event_id }
  end
end
