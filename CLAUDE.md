# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

This is an **OpenClaw skill** called `claude-code-driver`. It teaches OpenClaw (the dispatcher agent) how to hand off coding tasks to Claude Code, which then owns the full cognitive loop: codebase exploration, planning, implementation, and verification.

OpenClaw acts as a prompt-shaping proxy — it does NOT write code itself. It constructs hand-off prompts from user requests and dispatches them to Claude Code via `scripts/invoke.sh` (which calls `claude --print`).

## Architecture

```
SKILL.md                    # Skill definition + dispatch logic (the main brain)
prompts/
  handoff-base.md           # One-shot template (small, well-defined tasks)
  plan-checkpoint.md        # Two-phase template (larger features, ambiguous scope)
  hotfix.md                 # Bug fix template (diagnosis + targeted repair)
  follow-up.md              # Follow-up template (incremental changes within a session)
scripts/
  invoke.sh                 # Shell wrapper around `claude --print` with timeout + session tracking
```

**Flow**: User request -> SKILL.md extracts Goal/Constraints/Scope/Verification -> selects mode (one-shot vs plan-checkpoint vs hotfix vs follow-up) -> reads the appropriate `prompts/*.md` template -> fills it in -> dispatches via `invoke.sh` or a Task tool subagent. For follow-up requests, OpenClaw passes the stored session_id to `invoke.sh` to resume the prior Claude Code session.

## Key Design Decisions

- **Four invocation modes**: one-shot (1-3 files), plan-checkpoint (4+ files or ambiguous), hotfix (known bug), follow-up (incremental changes within an existing session). When in doubt, use plan-checkpoint.
- **Session continuity**: `invoke.sh` uses `--output-format json` to capture `session_id` from Claude Code responses. Follow-up requests pass `--resume <session_id>` so Claude Code retains full context from prior turns. Plan-checkpoint Phase 2 also resumes Phase 1's session.
- **Four-component prompts**: Every hand-off must include Goal, Constraints, Scope Boundary, and Verification Instruction. Follow-up prompts are intentionally minimal since Claude Code already has context.
- **Fallback**: If `claude` CLI is unavailable, the skill instructs OpenClaw to use the Task tool with a subagent instead (session continuity is not available in this mode).
- **Default timeout**: 300s. Increase to 600-900 for larger tasks.

## Editing Guidelines

- Template placeholders use `[BRACKETS]` — keep this convention when modifying templates.
- Default constraints (follow existing patterns, no unrelated refactors, no unnecessary deps, backward compat) are defined in SKILL.md and repeated in each template. Keep them in sync.
- The `invoke.sh` script uses `set -euo pipefail` and relies on `timeout`, `claude`, and `python3` being in PATH. (`python3` is used for JSON parsing; the script falls back to raw output if unavailable.)
