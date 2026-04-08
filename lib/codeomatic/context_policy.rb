# frozen_string_literal: true

module Codeomatic
  module ContextPolicy
    DEFAULT_POLICY = "last_n_turns"
    DEFAULT_TURN_LIMIT = 12

    module_function

    def select_messages(messages, policy: default_policy, turn_limit: default_turn_limit)
      puts "Using context policy: #{policy}"
      ordered_messages = order_messages(messages)

      case policy
      when "all"
        ordered_messages
      when "last_n_turns"
        last_n_turns(ordered_messages, turn_limit:)
      else
        raise ArgumentError, "Unknown context policy: #{policy.inspect}"
      end
    end

    def default_policy
      ENV.fetch("CODEOMATIC_CONTEXT_POLICY", DEFAULT_POLICY)
    end

    def default_turn_limit
      raw = ENV["CODEOMATIC_CONTEXT_TURNS"]
      return DEFAULT_TURN_LIMIT if raw.nil? || raw.strip.empty?

      [raw.to_i, 1].max
    end

    def order_messages(messages)
      system_messages, non_system_messages = messages.partition { |message| message.role.to_s == "system" }
      system_messages + non_system_messages
    end

    def last_n_turns(messages, turn_limit:)
      system_messages, non_system_messages = messages.partition { |message| message.role.to_s == "system" }
      turns = group_into_turns(non_system_messages)

      system_messages + turns.last(turn_limit).flatten
    end

    def group_into_turns(messages)
      turns = []
      current_turn = []

      messages.each do |message|
        if message.role.to_s == "user" && !current_turn.empty?
          turns << current_turn
          current_turn = []
        end

        current_turn << message
      end

      turns << current_turn unless current_turn.empty?
      turns
    end
  end
end
