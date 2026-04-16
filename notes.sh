#!/bin/bash
# notes.sh — Sticky note read/write

NOTE_FILE="$HOME/.config/eww/data/note.txt"
mkdir -p "$(dirname "$NOTE_FILE")"

case "$1" in
  write)
    shift
    echo "$@" > "$NOTE_FILE"
    ;;
  save)
    # Already saved on write; this is a visual confirmation hook
    notify-send "Note Saved" "Your note has been saved." -i dialog-information 2>/dev/null
    ;;
  read)
    cat "$NOTE_FILE" 2>/dev/null || echo ""
    ;;
  *)
    cat "$NOTE_FILE" 2>/dev/null || echo ""
    ;;
esac
