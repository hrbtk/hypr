#!/bin/bash
. "$(dirname "$0")/lib.sh"
need bluetoothctl

powered() { bluetoothctl show | grep -q 'Powered: yes'; }
connected() { bluetoothctl info "$1" | grep -q 'Connected: yes'; }

if ! powered; then
  choice=$(printf 'Turn Bluetooth on\n' | menu "Bluetooth" 1 360px) || exit 0
  [ -n "$choice" ] && bluetoothctl power on >/dev/null && notify "Bluetooth" "Turned on"
  exit 0
fi

entries=("Scan for new devices" "Turn Bluetooth off")
while read -r _ mac name; do
  [ -z "$mac" ] && continue
  connected "$mac" && mark="● " || mark="  "
  entries+=("$(printf '%s%s\t%s' "$mark" "$name" "$mac")")
done < <(bluetoothctl devices Paired)

choice=$(printf '%s\n' "${entries[@]}" |
  menu "Bluetooth" 8 440px -display-columns 1 -display-column-separator '\t') || exit 0
[ -z "$choice" ] && exit 0

case "$choice" in
  "Turn Bluetooth off")
    bluetoothctl power off >/dev/null && notify "Bluetooth" "Turned off"
    exit 0 ;;
  "Scan for new devices")
    notify "Bluetooth" "Scanning for 8 seconds…"
    bluetoothctl --timeout 8 scan on >/dev/null 2>&1
    paired=$(bluetoothctl devices Paired | awk '{print $2}')
    new=()
    while read -r _ mac name; do
      [ -z "$mac" ] && continue
      grep -Fxq "$mac" <<< "$paired" && continue
      new+=("$(printf '%s\t%s' "$name" "$mac")")
    done < <(bluetoothctl devices)
    [ ${#new[@]} -eq 0 ] && { notify "Bluetooth" "No new devices found"; exit 0; }
    pick=$(printf '%s\n' "${new[@]}" |
      menu "Pair device" 8 440px -display-columns 1 -display-column-separator '\t') || exit 0
    [ -z "$pick" ] && exit 0
    mac=${pick##*$'\t'}; name=${pick%%$'\t'*}
    notify "Bluetooth" "Pairing with $name…"
    if bluetoothctl pair "$mac" >/dev/null 2>&1 &&
       bluetoothctl trust "$mac" >/dev/null 2>&1 &&
       bluetoothctl connect "$mac" >/dev/null 2>&1; then
      notify "Bluetooth" "Connected to $name"
    else
      notify "Bluetooth" "Pairing with $name failed"
    fi
    exit 0 ;;
esac

mac=${choice##*$'\t'}
name=$(printf '%s' "${choice%%$'\t'*}" | sed 's/^[● ]* *//')
if connected "$mac"; then
  bluetoothctl disconnect "$mac" >/dev/null 2>&1 && notify "Bluetooth" "Disconnected from $name"
else
  notify "Bluetooth" "Connecting to $name…"
  if timeout 15 bluetoothctl connect "$mac" >/dev/null 2>&1; then
    notify "Bluetooth" "Connected to $name"
  else
    notify "Bluetooth" "Could not connect to $name"
  fi
fi
