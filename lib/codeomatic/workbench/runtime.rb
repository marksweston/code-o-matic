# frozen_string_literal: true

require "json"
require "stringio"

module Codeomatic
  module Workbench
    class Runtime
      PREVIEW_LIMIT = 1_500

      def initialize(session)
        @session = session
        @context = Context.new(session)
        @host = Host.new(self)
        @binding = @host.__workbench_binding__
        @loaded = false
      end

      def evaluate(code)
        ensure_loaded!
        outcome = run(code)

        event = session.events.create!(
          position: next_position,
          code: code,
          status: outcome[:status],
          stdout_preview: outcome[:stdout_preview],
          stderr_preview: outcome[:stderr_preview],
          result_preview: outcome[:result_preview],
          result_class: outcome[:result_class],
          error_class: outcome[:error_class],
          error_message: outcome[:error_message]
        )

        format_response(outcome).merge(
          event_id: event.id,
          position: event.position,
          replay_status: session.reload.replay_status
        )
      end

      def state
        record = session.reload

        {
          exists: true,
          session_id: record.id,
          chat_id: record.chat_id,
          workspace_root: record.workspace_root,
          replay_status: record.replay_status,
          replay_error: record.last_replay_error,
          last_replayed_at: record.last_replayed_at,
          artifact_names: ArtifactStore.names(record.artifacts),
          notebook_event_count: record.events.count,
          local_variables: binding.local_variables.map(&:to_s).sort
        }
      end

      def context
        @context
      end

      def artifact_set(name, value)
        artifacts = session.reload.artifacts || {}
        artifacts[name.to_s] = ArtifactStore.dump(value)
        session.update!(artifacts:)
        value
      end

      def artifact_get(name)
        ArtifactStore.load((session.reload.artifacts || {})[name.to_s])
      end

      def artifact_list
        ArtifactStore.names(session.reload.artifacts)
      end

      def sub_llm(prompt, context: nil)
        prompt_text = build_sub_llm_prompt(prompt, context)
        response = RubyLLM.chat(
          model: session.chat.model_id,
          provider: session.chat.provider&.to_sym,
          assume_model_exists: true
        ).ask(prompt_text)

        response.content
      end

      def ensure_loaded!
        return if @loaded

        replay!
        @loaded = true
      end

      private

      attr_reader :binding, :host, :session

      def replay!
        session.update!(replay_status: "replaying", last_replay_error: nil)

        session.events.each do |event|
          outcome = run(event.code)
          next if outcome[:status] == event.status

          session.update!(
            replay_status: "failed",
            last_replay_error: "Replay diverged at event #{event.position}: expected #{event.status}, got #{outcome[:status]}",
            last_replayed_at: Time.now
          )
          return
        end

        session.update!(replay_status: "ok", last_replay_error: nil, last_replayed_at: Time.now)
      rescue StandardError, ScriptError => e
        session.update!(
          replay_status: "failed",
          last_replay_error: "Replay failed: #{e.class}: #{e.message}",
          last_replayed_at: Time.now
        )
      end

      def run(code)
        stdout_io = StringIO.new
        stderr_io = StringIO.new
        previous_stdout = $stdout
        previous_stderr = $stderr
        $stdout = stdout_io
        $stderr = stderr_io

        result = eval(code, binding, "(workbench)", 1) # rubocop:disable Security/Eval

        {
          status: "ok",
          stdout_preview: preview(stdout_io.string),
          stderr_preview: preview(stderr_io.string),
          result_preview: preview(render_value(result)),
          result_class: result.class.name
        }
      rescue StandardError, ScriptError => e
        {
          status: "error",
          stdout_preview: preview(stdout_io.string),
          stderr_preview: preview(stderr_io.string),
          result_preview: nil,
          result_class: nil,
          error_class: e.class.name,
          error_message: preview("#{e.class}: #{e.message}")
        }
      ensure
        $stdout = previous_stdout
        $stderr = previous_stderr
      end

      def next_position
        session.events.maximum(:position).to_i + 1
      end

      def format_response(outcome)
        {
          status: outcome[:status],
          stdout_preview: outcome[:stdout_preview],
          stderr_preview: outcome[:stderr_preview],
          result_preview: outcome[:result_preview],
          result_class: outcome[:result_class],
          error_class: outcome[:error_class],
          error_message: outcome[:error_message],
          artifact_names: artifact_list
        }
      end

      def preview(text)
        return nil if text.nil? || text.empty?

        text.length > PREVIEW_LIMIT ? "#{text[0, PREVIEW_LIMIT]}...(truncated)" : text
      end

      def render_value(value)
        case value
        when String
          value
        when Hash, Array
          JSON.pretty_generate(value)
        else
          value.inspect
        end
      rescue StandardError
        value.inspect
      end

      def build_sub_llm_prompt(prompt, extra_context)
        return prompt if extra_context.nil?

        context_text = render_value(extra_context)
        "Context:\n#{context_text}\n\nPrompt:\n#{prompt}"
      end

      class Host
        def initialize(runtime)
          @runtime = runtime
        end

        def __workbench_binding__
          binding
        end

        def context
          @runtime.context
        end

        def artifact_set(name, value)
          @runtime.artifact_set(name, value)
        end

        def artifact_get(name)
          @runtime.artifact_get(name)
        end

        def artifact_list
          @runtime.artifact_list
        end

        def sub_llm(prompt, context: nil)
          @runtime.sub_llm(prompt, context:)
        end
      end
    end
  end
end
