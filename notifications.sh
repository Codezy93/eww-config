#!/bin/bash
# notifications.sh — Notification management
# Supports: swaync (default for Hyprland), dunst fallback

# Detect notification daemon
if command -v swaync-client &>/dev/null; then
  DAEMON="swaync"
elif command -v dunstctl &>/dev/null; then
  DAEMON="dunst"
else
  DAEMON="none"
fi

case "$1" in
  count)
    if [ "$DAEMON" = "swaync" ]; then
      swaync-client -c 2>/dev/null || echo "0"
    elif [ "$DAEMON" = "dunst" ]; then
      dunstctl count waiting 2>/dev/null || echo "0"
    else
      echo "0"
    fi
    ;;
  list)
    if [ "$DAEMON" = "swaync" ]; then
      # swaync stores notifications in its own DB
      # We parse from dbus or the JSON log
      notif_log="$HOME/.local/share/swaync/notifications.json"
      if [ -f "$notif_log" ]; then
        jq -c '[.[] | {
          id: .id,
          app: (.app_name // "System"),
          summary: (.summary // ""),
          body: (.body // ""),
          time: (.time // "")
        }] | reverse | .[0:20]' "$notif_log" 2>/dev/null || echo "[]"
      else
        echo "[]"
      fi
    elif [ "$DAEMON" = "dunst" ]; then
      # dunst history via dunstctl
      dunstctl history 2>/dev/null | jq -c '[.data[0][] | {
        id: .id.data,
        app: (.appname.data // "System"),
        summary: (.summary.data // ""),
        body: (.body.data // ""),
        time: (.timestamp.data // "" | tostring | .[0:5])
      }] | .[0:20]' 2>/dev/null || echo "[]"
    else
      echo "[]"
    fi
    ;;
  dismiss)
    id="$2"
    if [ "$DAEMON" = "swaync" ]; then
      swaync-client --close-notification "$id" 2>/dev/null
    elif [ "$DAEMON" = "dunst" ]; then
      dunstctl close 2>/dev/null
    fi
    ;;
  clear)
    if [ "$DAEMON" = "swaync" ]; then
      swaync-client --close-all 2>/dev/null
    elif [ "$DAEMON" = "dunst" ]; then
      dunstctl close-all 2>/dev/null
    fi
    ;;
  *)
    echo "Usage: $0 {count|list|dismiss ID|clear}"
    ;;
esac
