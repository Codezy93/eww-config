#!/bin/bash
# spotify.sh — Media info via playerctl (works with Spotify, browsers, etc.)

PLAYER="spotify"  # Change to "playerctld" for auto-detect

status=$(playerctl -p "$PLAYER" status 2>/dev/null || echo "Stopped")

if [ "$status" = "Stopped" ] || [ "$status" = "No players found" ]; then
  echo '{"title":"Not Playing","artist":"","art":"","status":"Stopped","progress":0}'
  exit 0
fi

title=$(playerctl -p "$PLAYER" metadata title 2>/dev/null || echo "Unknown")
artist=$(playerctl -p "$PLAYER" metadata artist 2>/dev/null || echo "Unknown")
art=$(playerctl -p "$PLAYER" metadata mpris:artUrl 2>/dev/null || echo "")
position=$(playerctl -p "$PLAYER" position 2>/dev/null || echo 0)
length_us=$(playerctl -p "$PLAYER" metadata mpris:length 2>/dev/null || echo 0)

# Calculate progress percentage
if [ "$length_us" -gt 0 ] 2>/dev/null; then
  length_s=$(echo "$length_us / 1000000" | bc -l 2>/dev/null || echo 1)
  progress=$(echo "$position / $length_s * 100" | bc -l 2>/dev/null || echo 0)
  progress=$(printf "%.0f" "$progress")
else
  progress=0
fi

# Escape for JSON
title=$(echo "$title" | sed 's/"/\\"/g; s/\\/\\\\/g')
artist=$(echo "$artist" | sed 's/"/\\"/g; s/\\/\\\\/g')

cat <<EOF
{"title":"${title}","artist":"${artist}","art":"${art}","status":"${status}","progress":${progress}}
EOF
