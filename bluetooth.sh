#!/bin/bash
# bluetooth.sh — Bluetooth status, device name, toggle

case "$1" in
  device)
    # Get first connected device name
    device=$(bluetoothctl devices Connected 2>/dev/null | head -1 | cut -d' ' -f3-)
    [ -z "$device" ] && echo "No device" || echo "$device"
    ;;
  toggle)
    powered=$(bluetoothctl show 2>/dev/null | grep "Powered:" | awk '{print $2}')
    if [ "$powered" = "yes" ]; then
      bluetoothctl power off
    else
      bluetoothctl power on
    fi
    ;;
  toggle_status)
    powered=$(bluetoothctl show 2>/dev/null | grep "Powered:" | awk '{print $2}')
    [ "$powered" = "yes" ] && echo "on" || echo "off"
    ;;
  *)
    powered=$(bluetoothctl show 2>/dev/null | grep "Powered:" | awk '{print $2}')
    [ "$powered" = "yes" ] && echo "on" || echo "off"
    ;;
esac
