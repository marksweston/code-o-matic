# codeomatic

`codeomatic` is a Ruby command-line coding agent harness built on `RubyLLM`. It provides an interactive terminal chat experience with tool access and persisted chat history so a developer can work with an LLM in an agentic way.

## Who It's For

This app is for developers who want a terminal-based coding assistant, especially for Ruby or JavaScript web/backend work.

## What It Does

- Starts an interactive CLI chat loop.
- Supports `/exit`, `/resume <chat_id>`, and `/reload` commands.
- Configures LLM access through `RubyLLM`.
- Loads instructions from built-in prompts plus local `AGENTS.md` files.
- Persists chats, messages, tool calls, and model metadata in SQLite.
- Exposes built-in tools for reading files, listing files, editing files, running shell commands, and querying the user.

## Getting Started

1. Install dependencies:

   ```sh
   bundle install
   ```

2. Run database migrations:

   ```sh
   bin/migrate
   ```

3. Set at least one provider API key:

   ```sh
   export GEMINI_API_KEY=...
   # or
   export OPENROUTER_API_KEY=...
   ```

4. Start the app:

   ```sh
   ruby exe/code-o-matic
   ```

## Runtime Notes

- The default configured model is `moonshotai/kimi-k2.5`.
- Chat history is stored in the local SQLite database `code_o_matic_1337.sqlite3`.
- Logs are written to `logs/ruby_llm.log` and `logs/active_record.log`.
- Prompt context is assembled in the local `Chat#order_messages_for_llm` override, which RubyLLM calls while rebuilding prompt history for each completion.
- By default, `codeomatic` replays all system messages plus the last 12 conversation turns.
- You can change this without code changes by setting `CODEOMATIC_CONTEXT_POLICY=all` or `CODEOMATIC_CONTEXT_TURNS=<n>`.

## How It Works

- `exe/code-o-matic` is the entry point.
- `Agent` owns the REPL loop, command handling, and chat initialization.
- Prompt content comes from the built-in persona plus `AGENTS.md` files in the repo root and `~/.config/code-o-matic/AGENTS.md` when present.
- Persistence is handled through ActiveRecord models backed by SQLite and RubyLLM's ActiveRecord helpers.

## Repo Gaps

- Automated test commands: Not found in repo.
- Example environment file: Not found in repo.
- Packaging or release workflow: Not found in repo.
