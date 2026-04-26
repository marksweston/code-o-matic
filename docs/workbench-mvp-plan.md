# Workbench MVP for `code-o-matic`

## Summary

- Add a persistent, per-chat Ruby `workbench` that the model can use through a single main tool call.
- The workbench is the MVP RLM adaptation: conversation context lives outside the root transcript in a persistent programmable environment, recursive model calls are available from inside that environment, and the root chat stays compact because intermediate work remains in the workbench.
- Keep the MVP intentionally simple: no compaction, no storage/performance optimization, trusted in-process Ruby, and best-effort replay only.

## Implementation Changes

- Add a DB-backed workbench subsystem linked to `Chat` with:
  - one implicit workbench per chat
  - a notebook/event log of executed cells
  - persisted artifacts and replay metadata
  - replay-on-resume behavior that rebuilds the workbench by re-running saved cells
- Use an in-process Ruby runtime for the workbench.
  - The workbench is trusted code, not a sandbox.
  - The facade is the supported interface, not a hard isolation boundary.
  - Replay after restart is best-effort and may diverge if earlier cells touched files, shell, time, randomness, or other outside state.
- Expose a host-backed lazy `context` object inside the workbench.
  - `context` provides the supported path to conversation state, instructions, prior tool results, artifact access, and other host-managed data.
  - Do not make ActiveRecord models or raw app internals the primary API.
  - Do not add bespoke file/search helpers for MVP; the model can use normal Ruby and the core/standard libraries for filesystem and search work.
- Add a minimal root tool surface with auto-open behavior.
  - `workbench(code:)` is the main tool. On first use it creates or restores the current chat’s workbench, then evaluates Ruby in that persistent environment.
  - `workbench_state()` reports compact metadata such as whether a workbench exists, artifact names, notebook size, and replay status.
- Provide only the workbench-specific helpers the language itself does not already provide:
  - `context`
  - artifact helpers
  - `sub_llm(prompt, context: nil)` for recursive model calls using the same default model as the parent chat
- Keep recursive child workbench/session management internal.
  - Do not expose `sub_workbench` as a model-facing tool or helper in MVP.
  - If isolated child workbench instances are needed to implement `sub_llm`, that is a host-side implementation detail.

## Public Interfaces

- New tool: `workbench(code:)`
  - Executes Ruby in the implicit persistent workbench for the current chat.
  - Auto-creates or restores the workbench on first use.
  - Returns compact result previews and artifact references instead of dumping large outputs into chat history.
- New tool: `workbench_state()`
  - Returns compact metadata about the current chat’s workbench.
- New helper API inside the workbench:
  - `context`
  - artifact helpers
  - `sub_llm(prompt, context: nil)`
- New persistence schema:
  - workbench/session record linked to chat
  - notebook/eval event records linked to the workbench
  - artifact storage sufficient for replay and inspection

## Test Plan

- Unit tests for:
  - implicit workbench creation and lookup by chat
  - notebook event persistence
  - replay-on-resume rebuilding a workbench from saved cells
  - `context` facade behavior and lazy host-backed access
  - artifact helpers and `sub_llm` plumbing
- Integration tests for:
  - repeated `workbench` use on a repo reasoning task without bloating chat history
  - `/resume <chat_id>` restoring a prior workbench by replay
  - `sub_llm` using explicit passed context while keeping the parent workbench persistent
  - replay divergence cases being surfaced clearly rather than hidden
- Manual checks for:
  - the model can solve a task by writing Ruby procedures in the workbench
  - large intermediate results stay in the workbench, not the root transcript
  - ordinary non-workbench chats still behave as they do today

## Assumptions

- MVP only: no compaction, no token-budget management inside the workbench, and no storage/performance optimization.
- The workbench is trusted and in-process; it is not a security sandbox.
- Replay is best-effort, not deterministic.
- `workbench` is the user-facing abstraction; “REPL” remains an implementation detail.
