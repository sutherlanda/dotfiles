#!/usr/bin/env bash

# Claude Code status line: model and effort, directory and git branch, and how
# full the context window is (yellow from 60%, red from 80%).
# Registered as statusLine in settings.base.json; reads session JSON on stdin.

input="$(cat)"
command -v jq >/dev/null || exit 0

# Unit separator rather than tabs: read collapses empty tab-separated fields
IFS=$'\037' read -r model effort dir ctx < <(
  jq -r '[
    .model.display_name // "",
    .effort.level // "",
    .workspace.current_dir // .cwd // "",
    (.context_window.used_percentage // "" | if . == "" then "" else floor | tostring end)
  ] | join("\u001f")' <<<"$input" 2>/dev/null
)

dim=$'\033[2m' reset=$'\033[0m' yellow=$'\033[33m' red=$'\033[31m'
sep=" ${dim}|${reset} "

out="$model"
[ -n "$effort" ] && out+=" ${dim}${effort}${reset}"

if [ -n "$dir" ]; then
  out+="${sep}${dir##*/}"
  branch="$(git --no-optional-locks -C "$dir" branch --show-current 2>/dev/null)"
  [ -n "$branch" ] && out+=" ${dim}${branch}${reset}"
fi

if [ -n "$ctx" ]; then
  color=""
  if [ "$ctx" -ge 80 ]; then color="$red"; elif [ "$ctx" -ge 60 ]; then color="$yellow"; fi
  out+="${sep}${color}ctx ${ctx}%${reset}"
fi

printf '%s\n' "$out"
