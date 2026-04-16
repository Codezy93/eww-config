#!/bin/bash
# workspaces.sh — Hyprland workspace info as JSON

case "$1" in
  active)
    hyprctl activeworkspace -j 2>/dev/null | jq -r '.id' || echo "1"
    ;;
  listen)
    # Stream workspace changes via socat
    socat -u "UNIX-CONNECT:/tmp/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" - 2>/dev/null | while read -r line; do
      # Re-emit workspace JSON on any workspace event
      if echo "$line" | grep -qE "workspace|focusedmon"; then
        "$0"
      fi
    done
    ;;
  *)
    # Generate workspace JSON array
    active=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id' || echo "1")
    occupied=$(hyprctl workspaces -j 2>/dev/null | jq -r '.[].id' || echo "1")

    json="["
    first=true
    for i in $(seq 1 9); do
      is_active="false"
      is_occupied="false"
      [ "$i" = "$active" ] && is_active="true"
      echo "$occupied" | grep -qw "$i" && is_occupied="true"

      $first || json+=","
      first=false
      json+="{\"id\":${i},\"active\":${is_active},\"occupied\":${is_occupied}}"
    done
    json+="]"
    echo "$json"
    ;;
esac
