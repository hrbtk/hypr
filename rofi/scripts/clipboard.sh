#!/bin/bash
# Enter: copy entry.  Alt+Delete: remove entry from history.
. "$(dirname "$0")/lib.sh"
need cliphist wl-copy

selection=$(cliphist list | menu "Search clipboard…" 10 640px \
  -display-columns 2 -kb-custom-1 "Alt+Delete")
rc=$?

case $rc in
  0)  printf '%s' "$selection" | cliphist decode | wl-copy ;;
  10) printf '%s' "$selection" | cliphist delete ;;
esac
