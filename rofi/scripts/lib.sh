#!/bin/bash
# Shared helpers for the rofi menus. Source it: . "$(dirname "$0")/lib.sh"
# Colors and layout are NOT here: they live in ../theme.rasi (loaded by
# ../config.rasi). This file only holds per-menu sizing and small helpers.

# menu PLACEHOLDER MAX_LINES WIDTH [extra rofi args...]   (entries on stdin)
# Lists shrink to fit; MAX_LINES is the cap. Prints the chosen line.
menu() {
  local placeholder=$1 lines=$2 width=$3
  shift 3
  rofi -dmenu -i \
    -theme-str "window { width: ${width}; } listview { lines: ${lines}; } entry { placeholder: \"${placeholder}\"; }" \
    "$@"
}

# ask PLACEHOLDER [secret]   Free-text prompt with no list. Prints the answer.
ask() {
  local args=()
  [ "${2:-}" = secret ] && args+=(-password)
  rofi -dmenu "${args[@]}" -l 0 \
    -theme-str "window { width: 360px; } listview { enabled: false; } mainbox { children: [inputbar]; } entry { placeholder: \"$1\"; }" \
    < /dev/null
}

# notify TITLE [BODY]
notify() { notify-send -a rofi-menu "$@"; }

# need CMD...   Abort with a notification if a dependency is missing.
need() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null || { notify "Missing dependency" "$c"; exit 1; }
  done
}
