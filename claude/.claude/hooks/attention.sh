#!/usr/bin/env bash

# Agent hook: flag the tmux session an agent is running in when it finishes or
# is waiting on you, so it stands out among several sessions. Used by Claude
# Code (Notification, Stop) and by Codex (PermissionRequest, Stop).
#
# Usage: attention.sh [agent-name]    name shown in the notification title,
#                                     default "Claude"
#
#   - rings the bell in the agent's pane: tmux marks the window, and the status
#     line lists every session with a marked window (see ~/.tmux.conf)
#   - sends a desktop notification through the terminal (OSC 99, kitty), shown
#     only while the terminal isn't the focused app
#
# Does nothing when you're already looking at that window, when the window is
# already flagged, for headless runs (claude -p), or outside tmux.
#
# The desktop notification needs notifications allowed for the terminal app in
# macOS System Settings; without that only the bell gets through.
# Registered in settings.base.json (Claude Code) and ~/.codex/hooks.json
# (Codex); reads the hook's JSON on stdin.

agent="${1:-Claude}"
input="$(cat)"

[ -n "${TMUX_PANE:-}" ] || exit 0
# Headless runs (claude -p, the SDK) started from a pane have nobody waiting
case "${CLAUDE_CODE_ENTRYPOINT:-}" in sdk-*) exit 0 ;; esac
command -v tmux >/dev/null || exit 0

IFS='|' read -r window_active window_bell pane_tty session < <(
  tmux display-message -p -t "$TMUX_PANE" '#{window_active}|#{window_bell_flag}|#{pane_tty}|#{session_name}' 2>/dev/null
)
[ -n "$session" ] || exit 0

# Already flagged and not yet looked at: don't ring or notify again
[ "$window_bell" = 1 ] && exit 0

# Already on screen: the window is the session's current one and a focused
# terminal is showing that session
if [ "$window_active" = 1 ] &&
  tmux list-clients -t "=$session" -F '#{client_flags}' 2>/dev/null | grep -q focused; then
  exit 0
fi

event="" message=""
if command -v jq >/dev/null; then
  event="$(jq -r '.hook_event_name // empty' <<<"$input" 2>/dev/null)"
  message="$(jq -r '.message // empty' <<<"$input" 2>/dev/null)"
fi
if [ -z "$message" ]; then
  case "$event" in
    Stop) message="Finished" ;;
    PermissionRequest) message="Needs your approval" ;;
    *) message="Needs your attention" ;;
  esac
fi
# One line, no control characters (they'd end the escape sequence early)
title="$(printf '%s: %s' "$agent" "$session" | tr -d '\000-\037\177')"
message="$(printf '%s' "$message" | tr '\n' ' ' | tr -d '\000-\037\177' | cut -c1-200)"

# Bell: sets the window's bell flag (and #{session_alerts}) unless it's the
# window you're viewing
[ -w "$pane_tty" ] && printf '\a' >"$pane_tty"

# The notification goes straight to each attached terminal, since a pane in a
# detached session has no client for tmux to pass it through to. Terminals
# that don't know OSC 99 ignore it.
id="agent-${TMUX_PANE#%}"
while read -r client_tty; do
  [ -w "$client_tty" ] || continue
  # \033\134 is ESC \ (the string terminator)
  printf '\033]99;i=%s:d=0:o=unfocused;%s\033\134\033]99;i=%s:d=1:o=unfocused:p=body;%s\033\134' \
    "$id" "$title" "$id" "$message" >"$client_tty"
done < <(tmux list-clients -F '#{client_tty}' 2>/dev/null)

# Redraw status lines now rather than at the next status-interval
while read -r client; do
  tmux refresh-client -S -t "$client" 2>/dev/null
done < <(tmux list-clients -F '#{client_name}' 2>/dev/null)

exit 0
