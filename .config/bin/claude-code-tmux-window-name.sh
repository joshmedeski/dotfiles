#!/usr/bin/env bash
# Claude Code tmux window namer
#
# Renames the tmux window hosting a Claude Code session to reflect the
# session's current state, so background windows are readable at a glance
# from the status line.
#
# Usage: claude-code-tmux-window-name.sh <event>
#
#   start     SessionStart      🤖🙏  session opened, waiting for you
#   prompt    UserPromptSubmit  🤖⏳  working on your turn
#   tool      PostToolUse       (silent) flags tool errors for the stop state
#   compact   PreCompact        🤖🗜️  compacting context
#   notify    Notification      🤖❓  blocked, needs your input
#   stop      Stop              🤖🏁  turn finished clean, then decays
#                               🤖💥  turn finished but a tool errored
#   end       SessionEnd        restores the original window name
#   restore   (manual)          same as end, for cleaning up after a crash
#
# Hook JSON is read from stdin where the event needs it (`tool` only).
#
# Idle decay: a clean finish ages 🤖🏁 → 🤖🤙 → 🤖💤 so a glance at the status
# line separates "just landed" from "been sitting here for ten minutes". tmux
# formats can't do this themselves — there is no "now" to compare against
# (#{client_activity} is the last keypress, not the current time) and #{>:}
# compares as strings — so `stop` detaches a sleep chain instead. No polling:
# the job sleeps, writes one rename, sleeps again, exits.
#
# Cancellation is by generation counter rather than by tracking PIDs. Every
# state change bumps @ccwn_gen; a decay job captures the value it was spawned
# with and exits if it no longer matches. Stale jobs cost one sleeping process
# and cannot write over a window that has moved on.
#
# An errored turn (🤖💥) deliberately does not decay: an unread failure is
# exactly the thing that should keep staring back at you.
#
# Interaction with tmux-nerd-font-window-name: tmux disables
# `automatic-rename` on a window as soon as anything renames it manually, so
# the icon plugin would stay off for good. The original name and the
# automatic-rename setting are stashed in window options on the first rename
# and put back on `end`.

set -uo pipefail

event="${1:-}"
[ -n "$event" ] || { sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

# Nothing to do outside tmux, or when tmux isn't reachable.
[ -n "${TMUX_PANE:-}" ] || exit 0
command -v tmux >/dev/null 2>&1 || exit 0

pane="$TMUX_PANE"

# Seconds after a clean finish before the window ages to the next glyph.
DECAY_CHILL=${CCWN_DECAY_CHILL:-120}   # 🤖🏁 → 🤖🤙
DECAY_SLEEP=${CCWN_DECAY_SLEEP:-600}   # 🤖🤙 → 🤖💤

opt() { tmux show-options -wqv -t "$pane" "$1" 2>/dev/null; }
set_opt() { tmux set-option -wq -t "$pane" "$1" "$2" 2>/dev/null; }
unset_opt() { tmux set-option -wqu -t "$pane" "$1" 2>/dev/null; }

# Stash the pre-Claude window name once, so `end` can put it back.
stash_original() {
  [ "$(opt @ccwn_saved)" = "1" ] && return 0
  local name auto
  name=$(tmux display-message -p -t "$pane" '#{window_name}' 2>/dev/null) || return 0
  auto=$(tmux display-message -p -t "$pane" '#{automatic-rename}' 2>/dev/null)
  set_opt @ccwn_prev_name "$name"
  set_opt @ccwn_prev_auto "$auto"
  set_opt @ccwn_saved 1
}

rename() {
  stash_original
  tmux rename-window -t "$pane" "$1" 2>/dev/null
}

# Invalidate any in-flight decay job. Every state change calls this, so a job
# spawned by an earlier turn can tell that the window has moved on.
bump_gen() {
  local gen
  gen=$(opt @ccwn_gen)
  gen=$(( ${gen:-0} + 1 ))
  set_opt @ccwn_gen "$gen"
  printf '%s' "$gen"
}

# Age an idle window in the background: sleep, rename, sleep, rename, exit.
# Detached from stdio so the hook runner doesn't wait on the pipe, and guarded
# by the generation it was born with so it no-ops once the window has moved on.
schedule_decay() {
  local gen="$1"
  (
    sleep "$DECAY_CHILL"
    [ "$(opt @ccwn_gen)" = "$gen" ] || exit 0
    tmux rename-window -t "$pane" "🤖🤙" 2>/dev/null

    sleep "$(( DECAY_SLEEP - DECAY_CHILL ))"
    [ "$(opt @ccwn_gen)" = "$gen" ] || exit 0
    tmux rename-window -t "$pane" "🤖💤" 2>/dev/null
  ) </dev/null >/dev/null 2>&1 &
  disown 2>/dev/null || true
}

restore() {
  [ "$(opt @ccwn_saved)" = "1" ] || exit 0
  tmux rename-window -t "$pane" "$(opt @ccwn_prev_name)" 2>/dev/null
  # #{automatic-rename} renders as 1/0, but the option only takes on/off.
  [ "$(opt @ccwn_prev_auto)" = "1" ] &&
    tmux set-option -wq -t "$pane" automatic-rename on 2>/dev/null
  unset_opt @ccwn_prev_name
  unset_opt @ccwn_prev_auto
  unset_opt @ccwn_error
  unset_opt @ccwn_gen
  unset_opt @ccwn_saved
}

# True when a PostToolUse payload on stdin reports a failed tool call.
tool_errored() {
  command -v jq >/dev/null 2>&1 || return 1
  jq -e '
    (.tool_response? // empty)
    | if type == "object"
      then (.is_error == true or .interrupted == true or has("error"))
      else false
      end
  ' >/dev/null 2>&1
}

case "$event" in
  start)   bump_gen >/dev/null; rename "🤖🙏" ;;
  prompt)  bump_gen >/dev/null; unset_opt @ccwn_error; rename "🤖⏳" ;;
  compact) bump_gen >/dev/null; rename "🤖🗜️" ;;
  notify)  bump_gen >/dev/null; rename "🤖❓" ;;
  # Errors are recorded rather than shown live: a mid-turn 💥 would hide the
  # fact that Claude is still working. The turn's outcome shows up on stop.
  tool)    tool_errored && set_opt @ccwn_error 1 ;;
  stop)
    gen=$(bump_gen)
    if [ "$(opt @ccwn_error)" = "1" ]; then
      rename "🤖💥"
    else
      rename "🤖🏁"
      schedule_decay "$gen"
    fi
    ;;
  end|restore) bump_gen >/dev/null; restore ;;
  *) printf 'claude-code-tmux-window-name: unknown event %s\n' "$event" >&2; exit 1 ;;
esac

exit 0
