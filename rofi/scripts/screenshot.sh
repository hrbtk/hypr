#!/bin/bash
. "$(dirname "$0")/lib.sh"
need grim slurp jq wl-copy

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"

choice=$(printf '%s\n' \
  "Area to clipboard" "Area to file" \
  "Screen to clipboard" "Screen to file" \
  "Window to clipboard" "Window to file" |
  menu "Screenshot" 6 340px) || exit 0
[ -z "$choice" ] && exit 0

sleep 0.3 # let rofi disappear before capturing

args=()
case "$choice" in
  Area*)
    geom=$(slurp) || exit 0
    args=(-g "$geom") ;;
  Screen*)
    out=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
    [ -n "$out" ] && args=(-o "$out") ;;
  Window*)
    geom=$(hyprctl activewindow -j | jq -r 'select(.address != null) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
    [ -z "$geom" ] && { notify "Screenshot" "No active window"; exit 0; }
    args=(-g "$geom") ;;
esac

case "$choice" in
  *clipboard)
    if grim "${args[@]}" - | wl-copy --type image/png; then
      notify "Screenshot" "Copied to clipboard"
    fi ;;
  *file)
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
    if grim "${args[@]}" "$file"; then
      wl-copy --type image/png < "$file"
      notify "Screenshot saved" "$file"
    fi ;;
esac
