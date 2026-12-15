#!/bin/bash
. "$(dirname "$0")/lib.sh"

chosen=$(printf 'Lock\nSuspend\nLogout\nReboot\nShutdown\n' |
  menu "Power" 5 260px -no-show-icons) || exit 0

case "$chosen" in
  Lock)     loginctl lock-session ;;
  Suspend)  systemctl suspend ;;
  Logout)   loginctl terminate-session "$XDG_SESSION_ID" ;;
  Reboot)   systemctl reboot ;;
  Shutdown) systemctl poweroff ;;
esac
