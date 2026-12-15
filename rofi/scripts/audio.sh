#!/bin/bash
# Usage: audio.sh [output|input]   (no argument: ask which)
. "$(dirname "$0")/lib.sh"
need pactl jq

kind=${1:-}
if [ -z "$kind" ]; then
  kind=$(printf 'Output\nInput\n' | menu "Audio" 2 280px) || exit 0
  kind=${kind,,}
fi

case "$kind" in
  output) type=sink;   current=$(pactl get-default-sink) ;;
  input)  type=source; current=$(pactl get-default-source) ;;
  *) exit 1 ;;
esac

# "marker description<TAB>internal name": only the first column is shown
list=$(pactl -f json list "${type}s" | jq -r --arg cur "$current" '
  .[] | select(.name | endswith(".monitor") | not)
  | "\(if .name == $cur then "● " else "  " end)\(.description)\t\(.name)"')
[ -z "$list" ] && { notify "Audio" "No $kind devices found"; exit 0; }

choice=$(printf '%s\n' "$list" |
  menu "Audio $kind" 8 560px -display-columns 1 -display-column-separator '\t') || exit 0
[ -z "$choice" ] && exit 0
name=${choice##*$'\t'}

pactl "set-default-$type" "$name"
# move running streams to the new device
if [ "$type" = sink ]; then
  pactl list short sink-inputs | cut -f1 | xargs -r -I{} pactl move-sink-input {} "$name"
else
  pactl list short source-outputs | cut -f1 | xargs -r -I{} pactl move-source-output {} "$name"
fi
notify "Audio $kind" "$(printf '%s' "${choice%%$'\t'*}" | sed 's/^[● ]* *//')"
