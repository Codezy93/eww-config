#!/bin/bash
# volume.sh — Volume get/set/icon using WirePlumber (wpctl)

get_volume() {
  vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%.0f", $2 * 100}')
  echo "${vol:-0}"
}

get_mute() {
  wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -q "MUTED" && echo "yes" || echo "no"
}

case "$1" in
  get)
    get_volume
    ;;
  set)
    wpctl set-volume @DEFAULT_AUDIO_SINK@ "${2}%" 2>/dev/null
    ;;
  icon)
    muted=$(get_mute)
    vol=$(get_volume)
    if [ "$muted" = "yes" ]; then
      echo "󰝟"
    elif [ "$vol" -ge 66 ]; then
      echo "󰕾"
    elif [ "$vol" -ge 33 ]; then
      echo "󰖀"
    elif [ "$vol" -ge 1 ]; then
      echo "󰕿"
    else
      echo "󰝟"
    fi
    ;;
  toggle)
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle 2>/dev/null
    ;;
  *)
    get_volume
    ;;
esac
