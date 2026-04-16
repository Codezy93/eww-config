#!/bin/bash
# brightness.sh — Brightness get/set using brightnessctl

case "$1" in
  get)
    brightnessctl -m 2>/dev/null | awk -F, '{print substr($4, 1, length($4)-1)}' || echo "100"
    ;;
  set)
    brightnessctl set "${2}%" 2>/dev/null
    ;;
  *)
    brightnessctl -m 2>/dev/null | awk -F, '{print substr($4, 1, length($4)-1)}' || echo "100"
    ;;
esac
