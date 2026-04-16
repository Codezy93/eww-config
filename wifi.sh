#!/bin/bash
# wifi.sh — WiFi status, SSID, toggle

case "$1" in
  ssid)
    nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2 || echo "Disconnected"
    ;;
  toggle)
    status=$(nmcli radio wifi)
    if [ "$status" = "enabled" ]; then
      nmcli radio wifi off
    else
      nmcli radio wifi on
    fi
    ;;
  toggle_status)
    status=$(nmcli radio wifi)
    [ "$status" = "enabled" ] && echo "on" || echo "off"
    ;;
  *)
    # Default: on/off status
    status=$(nmcli radio wifi)
    [ "$status" = "enabled" ] && echo "on" || echo "off"
    ;;
esac
