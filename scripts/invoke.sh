#!/usr/bin/env bash
# invoke.sh — Dispatch a hand-off prompt to Claude Code
#
# Usage:
#   bash invoke.sh "<prompt>" [timeout_seconds] [session_id]
#
# Arguments:
#   prompt           The constructed hand-off prompt (required)
#   timeout_seconds  Max execution time in seconds (default: 300)
#   session_id       Resume a previous Claude Code session (optional)
#
# Output:
#   stdout: Claude Code's text response (same as before)
#   stderr: SESSION_ID=<uuid> (for OpenClaw to capture and reuse)
#
# The script uses `claude --print --output-format json` to capture the
# session_id from the response. If python3 is unavailable for JSON parsing,
# it falls back to raw output without session tracking.
#
# If `claude` CLI is not available, the script exits with code 127
# and prints a message suggesting alternative invocation methods.

set -euo pipefail

PROMPT="${1:?Usage: invoke.sh '<prompt>' [timeout_seconds] [session_id]}"
TIMEOUT="${2:-300}"
SESSION_ID="${3:-}"

# Portable timeout: use GNU timeout, gtimeout (macOS coreutils), or perl fallback
if command -v timeout &>/dev/null; then
    TIMEOUT_CMD="timeout"
elif command -v gtimeout &>/dev/null; then
    TIMEOUT_CMD="gtimeout"
else
    # perl-based fallback (available on macOS by default)
    _timeout() {
        local secs="$1"; shift
        perl -e 'alarm shift @ARGV; exec @ARGV' "$secs" "$@"
    }
    TIMEOUT_CMD="_timeout"
fi

# Check if claude CLI is available
if ! command -v claude &>/dev/null; then
    echo "ERROR: 'claude' CLI not found in PATH." >&2
    echo "" >&2
    echo "Alternative approaches:" >&2
    echo "  1. Install Claude Code: npm install -g @anthropic-ai/claude-code" >&2
    echo "  2. Use a subagent (Task tool) instead of this script" >&2
    echo "  3. Add claude to your PATH if it's installed elsewhere" >&2
    exit 127
fi

# Build the claude command arguments
CLAUDE_ARGS=(--print --output-format json)

if [ -n "$SESSION_ID" ]; then
    CLAUDE_ARGS+=(--resume "$SESSION_ID")
fi

# Run Claude Code with the hand-off prompt
echo "--- Claude Code Driver: Dispatching task ---" >&2
echo "Timeout: ${TIMEOUT}s" >&2
if [ -n "$SESSION_ID" ]; then
    echo "Resuming session: ${SESSION_ID}" >&2
fi
echo "---" >&2

RAW_OUTPUT=""
if RAW_OUTPUT=$($TIMEOUT_CMD "${TIMEOUT}" claude "${CLAUDE_ARGS[@]}" "${PROMPT}" 2>&1); then
    EXIT_CODE=0
else
    EXIT_CODE=$?
    if [ "$EXIT_CODE" -eq 124 ]; then
        echo "" >&2
        echo "ERROR: Claude Code timed out after ${TIMEOUT} seconds." >&2
        echo "Consider increasing the timeout for larger tasks." >&2
    fi
fi

# Try to parse JSON output for session_id and result text
if command -v python3 &>/dev/null; then
    # Extract session_id and emit to stderr
    PARSED_SESSION_ID=$(echo "$RAW_OUTPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('session_id', ''))
except (json.JSONDecodeError, KeyError):
    print('')
" 2>/dev/null || echo "")

    if [ -n "$PARSED_SESSION_ID" ]; then
        echo "SESSION_ID=${PARSED_SESSION_ID}" >&2
    fi

    # Extract result text and print to stdout
    RESULT_TEXT=$(echo "$RAW_OUTPUT" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('result', data.get('text', '')))
except (json.JSONDecodeError, KeyError):
    # Not valid JSON — print raw output
    print(sys.stdin.read(), end='')
" 2>/dev/null)

    if [ -n "$RESULT_TEXT" ]; then
        echo "$RESULT_TEXT"
    else
        # Fallback: print raw output if extraction returned empty
        echo "$RAW_OUTPUT"
    fi
else
    # No python3 — fall back to raw output without session tracking
    echo "WARNING: python3 not found — session tracking unavailable." >&2
    echo "$RAW_OUTPUT"
fi

exit "${EXIT_CODE}"
