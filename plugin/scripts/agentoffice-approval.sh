#!/bin/bash
#
# AgentOffice approval hook
#
# Claude Code and Codex run this on PermissionRequest, just before they ask the user to allow a tool.
# The terminal question still shows at once. While it is open, the AgentOffice app can
# answer it too: whichever answers first wins.
#
# 1. If the app is not open (no fresh .app-alive file), exit at once and change nothing.
# 2. Write <id>.request.json with what the tool will do, so the user can decide.
# 3. Wait for <id>.answer.json from the app, and pass its allow or deny back (both apps read the same answer format).
# 4. Stop waiting when the question was answered in the terminal (a newer event for the
#    same agent shows up in the session log), when the app closes, or after a time limit.
#
# Privacy: the request holds the command or file path, because a user cannot approve
# safely without it. It is readable only by the user and removed as soon as the hook ends.
# Safety: every failure path exits 0 with no output, which leaves the terminal question as is.

set -u
umask 077

BASE_DIR="${AGENTOFFICE_DIR:-$HOME/Library/Application Support/AgentOffice}"
APPROVALS_DIR="$BASE_DIR/Approvals"
EVENTS_DIR="$BASE_DIR/Events"
WAIT_SECONDS="${AGENTOFFICE_APPROVAL_WAIT:-300}"
# A wait that is not a plain number would stop the script halfway, so fall back to the default.
case "$WAIT_SECONDS" in
  "" | *[!0-9]*) WAIT_SECONDS=300 ;;
esac
ALIVE_SECONDS=15

# The first argument names the app that ran it ("claude" or "codex"); without it, Claude Code is assumed.
case "${1:-claude}" in
  codex) app="codex" ;;
  *) app="claude" ;;
esac

# Claude Code shows its terminal question while this hook waits. Codex shows it only after the hook
# ends, so a long wait would leave the terminal stuck. Codex waits a shorter time by default.
if [ "$app" = "codex" ] && [ -z "${AGENTOFFICE_APPROVAL_WAIT:-}" ]; then
  WAIT_SECONDS=120
fi

command -v jq >/dev/null 2>&1 || exit 0

app_is_open() {
  local alive="$APPROVALS_DIR/.app-alive" modified
  [ -f "$alive" ] || return 1
  modified="$(stat -f %m "$alive" 2>/dev/null)" || return 1
  [ $(( $(date +%s) - modified )) -le "$ALIVE_SECONDS" ]
}

app_is_open || exit 0

input="$(cat)" || exit 0

session="$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)"
case "$session" in
  "" | *[!A-Za-z0-9-]*) exit 0 ;;
esac
agent="$(printf '%s' "$input" | jq -r '.agent_id // empty' 2>/dev/null)"

# Some prompts are not about running a tool: a question with choices, or a plan to approve.
# Allow or Deny cannot answer them, so they stay in the terminal only.
tool="$(printf '%s' "$input" | jq -r '.tool_name // empty' 2>/dev/null)"
case "$tool" in
  AskUserQuestion | ExitPlanMode) exit 0 ;;
esac

id="$(uuidgen 2>/dev/null | tr 'A-Z' 'a-z')"
case "$id" in
  "" | *[!a-f0-9-]*) exit 0 ;;
esac

request="$APPROVALS_DIR/$id.request.json"
answer="$APPROVALS_DIR/$id.answer.json"
cleanup() { rm -f "$request" "$request.tmp" "$answer"; }
# The question file is removed however the script ends, so no question is left behind.
trap cleanup EXIT
trap 'exit 0' TERM INT HUP

# Only Claude Code sets this for its own hooks. Codex started from inside a Claude Code session
# inherits it, which would put the Codex session on the wrong floor.
project_dir=""
if [ "$app" = "claude" ]; then
  project_dir="${CLAUDE_PROJECT_DIR:-}"
fi
if [ -z "$project_dir" ]; then
  project_dir="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
fi

# What the tool will do, in one line the user can read. Paths under home start with ~.
printf '%s' "$input" | jq -c \
  --arg id "$id" --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --arg project "$(basename "${project_dir:-/}")" --arg home "$HOME" --arg app "$app" '
  def tidy: if startswith($home) then "~" + .[($home | length):] else . end;
  (.tool_input // {}) as $in
  | (($in.command // $in.input) | if type == "string" then .
      elif type == "array" then map(tostring) | join("\n") else null end) as $patch
  | {
      id: $id,
      session: .session_id,
      app: $app,
      agentId: .agent_id,
      project: $project,
      tool: .tool_name,
      summary: ((
        # A Codex patch holds the whole edit; the files it touches are what the user needs to see.
        # The patch may come as text or as a list, under "command" or "input".
        # If no file line is found, show its first line rather than nothing.
        if .tool_name == "apply_patch" and $patch != null then
          [$patch | splits("\r?\n")] as $lines
          | ([$lines[] | capture("^\\*\\*\\* (?<verb>Add|Update|Delete) File: (?<path>.+)$")?
              | "\(.verb) \(.path | tidy)"] | join(", ")) as $files
          | if $files != "" then $files
            else (first($lines[] | select(. != "" and . != "*** Begin Patch")) // "") end
        elif $in.command then $in.command
        elif $in.file_path then ($in.file_path | tidy)
        elif $in.notebook_path then ($in.notebook_path | tidy)
        elif $in.url then $in.url
        elif $in.query then $in.query
        elif $in.pattern then $in.pattern
        else "" end) | tostring | .[0:1000]),
      ts: $ts
    }
  | with_entries(select(.value != null))
' > "$request.tmp" 2>/dev/null || { cleanup; exit 0; }
mv "$request.tmp" "$request" 2>/dev/null || { cleanup; exit 0; }

# Lines already in the session log. A newer line showing the same agent moved on (the tool ran,
# another tool started, the turn ended) means the question was answered in the terminal.
# Notification is not one of them: Claude Code sends it while the question is still open.
log="$EVENTS_DIR/$session.jsonl"
seen_lines=0
if [ -f "$log" ]; then
  seen_lines="$(wc -l < "$log" | tr -d ' ')"
fi

answered_elsewhere() {
  [ -f "$log" ] || return 1
  tail -n +"$((seen_lines + 1))" "$log" 2>/dev/null \
    | jq -e --arg agent "$agent" '
        select((.agentId // "") == $agent)
        | select(.event | IN("PreToolUse", "PostToolUse", "Stop", "UserPromptSubmit", "SubagentStop", "SessionEnd"))' \
      >/dev/null 2>&1
}

deadline=$(( $(date +%s) + WAIT_SECONDS ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  if [ -f "$answer" ]; then
    decision="$(jq -r --arg id "$id" 'select(.id == $id) | .decision' "$answer" 2>/dev/null)"
    cleanup
    case "$decision" in
      allow)
        printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"allow"}}}'
        ;;
      deny)
        printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"Denied in AgentOffice."}}}'
        ;;
      # "terminal" and anything else: no output, so the question is asked in the terminal as usual.
    esac
    exit 0
  fi
  if [ ! -f "$request" ] || ! app_is_open || answered_elsewhere; then
    break
  fi
  sleep 0.5
done

cleanup
exit 0
