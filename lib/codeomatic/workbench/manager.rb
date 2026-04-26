# frozen_string_literal: true

module Codeomatic
  module Workbench
    module Manager
      class << self
        def evaluate(chat:, code:)
          runtime_for(chat).evaluate(code)
        end

        def state_for(chat:)
          session = Codeomatic::WorkbenchSession.find_by(chat_id: chat.id)
          return { exists: false, chat_id: chat.id } unless session

          runtime = registry[chat.id]
          runtime ? runtime.state : persisted_state(session)
        end

        def runtime_for(chat)
          registry[chat.id] ||= Runtime.new(session_for(chat))
        end

        def session_for(chat)
          Codeomatic::WorkbenchSession.find_or_create_by!(chat_id: chat.id) do |session|
            session.workspace_root = Dir.pwd
          end
        end

        def reset_runtime(chat_id)
          registry.delete(chat_id)
        end

        private

        def registry
          @registry ||= {}
        end

        def persisted_state(session)
          {
            exists: true,
            session_id: session.id,
            chat_id: session.chat_id,
            workspace_root: session.workspace_root,
            replay_status: session.replay_status,
            replay_error: session.last_replay_error,
            last_replayed_at: session.last_replayed_at,
            artifact_names: ArtifactStore.names(session.artifacts),
            notebook_event_count: session.events.count,
            local_variables: []
          }
        end
      end
    end
  end
end
