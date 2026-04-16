#!/bin/bash
# worldclock.sh — World clock with configurable cities
# Edit CITIES array to customize. First entry is PRIMARY (reference timezone).

# Config: "DisplayName|Timezone"
# Read from config file, falling back to defaults
CONF_FILE="$HOME/.config/eww/data/worldclock.conf"

CITIES=()
if [ -f "$CONF_FILE" ]; then
  while IFS= read -r line; do
    # Skip comments and empty lines
    [[ "$line" =~ ^#.*$ ]] && continue
    [[ -z "$line" ]] && continue
    CITIES+=("$line")
  done < "$CONF_FILE"
fi

# Fallback defaults if config is empty or missing
if [ ${#CITIES[@]} -eq 0 ]; then
  CITIES=(
    "Boston|America/New_York"
    "Dallas|America/Chicago"
    "London|Europe/London"
    "Tokyo|Asia/Tokyo"
    "Sydney|Australia/Sydney"
    "Berlin|Europe/Berlin"
    "Mumbai|Asia/Kolkata"
    "Dubai|Asia/Dubai"
    "Singapore|Asia/Singapore"
    "Shanghai|Asia/Shanghai"
  )
fi

# Primary timezone (first in list)
IFS='|' read -r primary_name primary_tz <<< "${CITIES[0]}"
primary_offset_sec=$(TZ="$primary_tz" date +%z | awk '{
  h = substr($0,1,3) + 0;
  m = substr($0,4,2) + 0;
  print (h * 3600) + (m * 60 * (h < 0 ? -1 : 1))
}')

json="["
first=true

for entry in "${CITIES[@]}"; do
  IFS='|' read -r name tz <<< "$entry"

  time_str=$(TZ="$tz" date '+%H:%M')
  date_str=$(TZ="$tz" date '+%b %d')

  # Calculate offset relative to primary
  city_offset_sec=$(TZ="$tz" date +%z | awk '{
    h = substr($0,1,3) + 0;
    m = substr($0,4,2) + 0;
    print (h * 3600) + (m * 60 * (h < 0 ? -1 : 1))
  }')

  diff_sec=$(( city_offset_sec - primary_offset_sec ))
  diff_h=$(( diff_sec / 3600 ))
  diff_m=$(( (diff_sec % 3600) / 60 ))
  [ $diff_m -lt 0 ] && diff_m=$(( -diff_m ))

  if [ $diff_sec -eq 0 ]; then
    offset_str="Primary"
  elif [ $diff_m -ne 0 ]; then
    if [ $diff_h -ge 0 ]; then
      offset_str="+${diff_h}:$(printf '%02d' $diff_m)h"
    else
      offset_str="${diff_h}:$(printf '%02d' $diff_m)h"
    fi
  else
    if [ $diff_h -ge 0 ]; then
      offset_str="+${diff_h}h"
    else
      offset_str="${diff_h}h"
    fi
  fi

  is_primary="false"
  [ "$name" = "$primary_name" ] && is_primary="true"

  $first || json+=","
  first=false
  json+="{\"name\":\"${name}\",\"time\":\"${time_str}\",\"date\":\"${date_str}\",\"offset\":\"${offset_str}\",\"primary\":${is_primary}}"
done

json+="]"
echo "$json"
