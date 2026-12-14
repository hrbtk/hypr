
#!/bin/bash

chosen=$(printf "Shutdown\nReboot\nLock\nLogout\nSuspend\nHybernate" | rofi -dmenu -i)

case "$chosen" in
	"Shutdown") systemctl poweroff ;;
	"Reboot") systemctl reboot ;;
    "Lock") loginctl lock-session ;;
	"Logout") loginctl terminate-user $USER ;;
	"Suspend") systemctl suspend ;;
	"Hybernate") systemscl hybernate ;;
	*) exit 1 ;;
esac
