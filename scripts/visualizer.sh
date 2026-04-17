#!/bin/bash
# visualizer.sh — Pipe cava output as JSON array for eww
# Requires: cava

CAVA_CONFIG="/tmp/eww_cava_config"

# Generate cava config for raw output
cat > "$CAVA_CONFIG" << 'CONF'
[general]
bars = 20
framerate = 30

[input]
method = pulse
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 100
CONF

# Pipe cava output, convert to JSON array
cava -p "$CAVA_CONFIG" 2>/dev/null | while IFS=';' read -r -a bars; do
  json="["
  first=true
  for bar in "${bars[@]}"; do
    [ -z "$bar" ] && continue
    $first || json+=","
    first=false
    json+="$bar"
  done
  json+="]"
  echo "$json"
done
