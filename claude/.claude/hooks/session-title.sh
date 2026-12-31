#!/usr/bin/env bash

# Agent hook (UserPromptSubmit): give the session its generated title as an
# explicit one, so Remote Control shows the same name on the phone as here.
# Claude Code writes that title after the first message, so it is picked up on
# the next one. A name set with /rename, --name or from the phone is kept.

command -v jq >/dev/null || exit 0
input="$(cat)"

# session_title is only present when the session has an explicit name
[ -z "$(jq -r '.session_title // empty' <<<"$input")" ] || exit 0

transcript="$(jq -r '.transcript_path // empty' <<<"$input")"
[ -f "$transcript" ] || exit 0

title="$(grep '"type":"ai-title"' "$transcript" | tail -n 1 | jq -r '.aiTitle // empty' 2>/dev/null)"
[ -n "$title" ] || exit 0

jq -n --arg title "$title" \
  '{hookSpecificOutput: {hookEventName: "UserPromptSubmit", sessionTitle: $title}}'
