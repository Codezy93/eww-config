#!/bin/bash
# launch.sh — Open, close, or toggle eww widgets
# Usage:
#   ./launch.sh open       — Open all widgets
#   ./launch.sh close      — Close all widgets
#   ./launch.sh toggle     — Toggle dashboard (all widgets except topbar)
#   ./launch.sh bar        — Toggle just the topbar
#   ./launch.sh powermenu  — Toggle power menu

EWW_CMD="eww"

# All dashboard windows (everything except topbar and powermenu)
DASHBOARD_WINDOWS=(
  "time_widget"
  "weather"
  "calendar"
  "worldclock"
  "spotify"
  "performance"
  "status"
  "notes"
  "controllers"
  "notifications"
  "workspaces"
  "tracker"
  "visualizer"
)

ALL_WINDOWS=("topbar" "${DASHBOARD_WINDOWS[@]}")

open_all() {
  for win in "${ALL_WINDOWS[@]}"; do
    $EWW_CMD open "$win" 2>/dev/null &
  done
  wait
}

close_all() {
  for win in "${ALL_WINDOWS[@]}" "powermenu"; do
    $EWW_CMD close "$win" 2>/dev/null &
  done
  wait
}

toggle_dashboard() {
  # Check if any dashboard window is open
  open_windows=$($EWW_CMD active-windows 2>/dev/null)
  if echo "$open_windows" | grep -q "time_widget"; then
    # Close dashboard
    for win in "${DASHBOARD_WINDOWS[@]}"; do
      $EWW_CMD close "$win" 2>/dev/null &
    done
  else
    # Open dashboard
    for win in "${DASHBOARD_WINDOWS[@]}"; do
      $EWW_CMD open "$win" 2>/dev/null &
    done
  fi
  wait
}

case "$1" in
  open)
    open_all
    ;;
  close)
    close_all
    ;;
  toggle)
    toggle_dashboard
    ;;
  bar)
    open_windows=$($EWW_CMD active-windows 2>/dev/null)
    if echo "$open_windows" | grep -q "topbar"; then
      $EWW_CMD close topbar
    else
      $EWW_CMD open topbar
    fi
    ;;
  powermenu)
    open_windows=$($EWW_CMD active-windows 2>/dev/null)
    if echo "$open_windows" | grep -q "powermenu"; then
      $EWW_CMD close powermenu
    else
      $EWW_CMD open powermenu
    fi
    ;;
  *)
    echo "Usage: $0 {open|close|toggle|bar|powermenu}"
    echo ""
    echo "  open       Open topbar + all dashboard widgets"
    echo "  close      Close everything"
    echo "  toggle     Toggle dashboard widgets (not topbar)"
    echo "  bar        Toggle only the topbar"
    echo "  powermenu  Toggle the power menu overlay"
    exit 1
    ;;
esac
