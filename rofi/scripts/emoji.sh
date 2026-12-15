#!/bin/bash
# Needs: unicode-emoji (data file), wl-clipboard, a color emoji font.
# Optional: wtype, to also type the emoji into the focused window.
. "$(dirname "$0")/lib.sh"
need wl-copy

data=${EMOJI_DATA:-/usr/share/unicode/emoji/emoji-test.txt}
[ -r "$data" ] || { notify "Emoji" "Install the unicode-emoji package"; exit 1; }

# fully-qualified entries without skin-tone variants: "😀  grinning face"
choice=$(awk '/; fully-qualified/ && !/skin tone/ {
    sub(/^[^#]*# */, ""); e = $1; n = $0
    sub(/^[^ ]+ +E[0-9.]+ +/, "", n)
    print e "  " n }' "$data" |
  menu "Emoji" 8 480px) || exit 0
[ -z "$choice" ] && exit 0

emoji=${choice%%  *}
printf '%s' "$emoji" | wl-copy
command -v wtype >/dev/null && { sleep 0.2; wtype "$emoji"; }
