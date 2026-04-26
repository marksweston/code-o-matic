# frozen_string_literal: true

module Codeomatic
  module Workbench
    class Context
      def initialize(session)
        @session = session
      end

      def chat_id
        session.chat_id
      end

      def workspace_root
        session.workspace_root
      end

      def instructions
        session.chat.messages_association.where(role: :system).order(:id).pluck(:content)
      end

      def messages(limit: nil)
        serialized = session.chat.messages_association.order(:id).map { |message| serialize_message(message) }
        limit ? serialized.last(limit) : serialized
      end

      def last_user_message
        message = session.chat.messages_association.where(role: :user).order(:id).last
        serialize_message(message) if message
      end

      def tool_calls
        session.chat.messages_association
               .order(:id)
               .flat_map(&:tool_calls_association)
               .map { |tool_call| serialize_tool_call(tool_call) }
      end

      def tool_results
        tool_calls.filter_map do |tool_call|
          next unless tool_call[:result]

          {
            id: tool_call[:id],
            name: tool_call[:name],
            result: tool_call[:result]
          }
        end
      end

      def artifacts
        ArtifactStore.load_all(session.reload.artifacts)
      end

      def artifact_names
        ArtifactStore.names(session.reload.artifacts)
      end

      def to_h
        {
          chat_id:,
          workspace_root:,
          instructions:,
          last_user_message:,
          artifact_names:
        }
      end

      private

      attr_reader :session

      def serialize_message(message)
        return nil unless message

        {
          id: message.id,
          role: message.role,
          content: message.content,
          tool_call_id: message.tool_call_id,
          input_tokens: message.respond_to?(:input_tokens) ? message.input_tokens : nil,
          output_tokens: message.respond_to?(:output_tokens) ? message.output_tokens : nil
        }.compact
      end

      def serialize_tool_call(tool_call)
        {
          id: tool_call.tool_call_id,
          name: tool_call.name,
          arguments: tool_call.arguments,
          message_id: tool_call.message_id,
          result: serialize_message(tool_call.result_association)
        }.compact
      end
    end
  end
end
