# AGENTS.md

## Project Overview
`codeomatic` is a Ruby command-line coding agent harness built on `RubyLLM`. The app launches an interactive terminal chat, attaches a small built-in toolset, and persists chats and related metadata through ActiveRecord + SQLite.

## What Future Agents Should Know
- The main entry point is `exe/code-o-matic`.
- The runtime loop lives in `lib/codeomatic/agent.rb`.
- RubyLLM configuration is in `lib/code_o_matic.rb`.
- Database connection setup is in `db/setup.rb`.
- Prompt loading is in `lib/codeomatic/prompts/`.
- Tool implementations live under `lib/codeomatic/`.
- ActiveRecord models are under `lib/codeomatic/models/`.

## Runtime Behavior
- The app starts by requiring Bundler, DB setup, models, tools, prompts, and then running `Agent.new.run`.
- `Agent.current_toolset` currently includes `Tools::ReadFile`, `Tools::ListFiles`, `Tools::EditFile`, `Tools::RunShellCommand`, and `Tools::QueryUser`.
- `/reload` reloads prompt instructions and reports which `AGENTS.md` files were found.
- `/resume <chat_id>` loads a previous persisted chat by ID.

## Prompt / Instruction Sources
- Repo-local instructions are loaded from `./AGENTS.md`.
- User-level instructions may also be loaded from `~/.config/code-o-matic/AGENTS.md`.
- `Prompts::PersonaAndRole.text` contains the built-in assistant behavior prompt.
- When editing agent behavior, check both prompt modules and `AGENTS.md` loading paths before making assumptions.

## Setup Commands
- Run `bundle install`
- Run `bin/migrate`
- Set `GEMINI_API_KEY` or `OPENROUTER_API_KEY` before launching the app

## Dependencies
- Relies on `RubyLLM` for core LLM functionality.
- Uses `sqlite3` and `activerecord` for persistence.
- Uses `readline` / `reline` for CLI interaction.

## Data / Persistence Notes
- The SQLite database file is `code_o_matic_1337.sqlite3` in the repo root.
- The schema persists chats, messages, tool calls, models, and `ruby_llm_vectors`.
- ActiveRecord logs go to `logs/active_record.log`.
- RubyLLM logs go to `logs/ruby_llm.log`.

## Code Style Guidelines
- Don't make changes just for style reasons.
- Any code changes must be related to the current user request.
- Prefer targeted edits over broad refactors unless the task explicitly calls for wider changes.

## Guardrails For Agentic Sessions
- Ground behavior claims in repo evidence; the README is sparse, so source facts from code when needed.
- Be careful with `Tools::EditFile`: it replaces only the first matching occurrence.
- Be careful with `Tools::RunShellCommand`: it prompts for interactive approval and executes the provided shell command directly.
- If you change persistence or model behavior, inspect both `db/schema.rb` and migrations in `db/migrate/`.
- If you change startup behavior, review both `exe/code-o-matic` and `lib/code_o_matic.rb`.

## Not Found In Repo
- Formal automated test suite commands.
- Sample env file.
- CI workflow configuration.
