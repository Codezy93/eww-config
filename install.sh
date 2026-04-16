#!/bin/bash
# install.sh — Set up eww frozen-glass config
# Run from the repo root: ./install.sh

set -e

EWW_DIR="$HOME/.config/eww"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "╔══════════════════════════════════════════════════╗"
echo "║  Frozen Glassmorphism — EWW Installer            ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# ── Check dependencies ────────────────────────────────────
echo "Checking dependencies..."
DEPS=(eww jq playerctl brightnessctl bc python3 curl socat cava)
MISSING=()
for dep in "${DEPS[@]}"; do
  if ! command -v "$dep" &>/dev/null; then
    MISSING+=("$dep")
  fi
done

if [ ${#MISSING[@]} -gt 0 ]; then
  echo ""
  echo "⚠  Missing packages: ${MISSING[*]}"
  echo ""
  echo "Install with your package manager, e.g.:"
  echo "  paru -S ${MISSING[*]}"
  echo ""
  read -p "Continue anyway? [y/N] " -n 1 -r
  echo
  [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
fi

# ── Check for Nerd Font ───────────────────────────────────
echo "Checking for Nerd Font..."
if ! fc-list | grep -qi "nerd"; then
  echo "⚠  No Nerd Font detected. Icons will not render correctly."
  echo "   Install one from: https://www.nerdfonts.com/"
  echo "   Recommended: JetBrainsMono Nerd Font"
  echo "     paru -S ttf-jetbrains-mono-nerd"
  echo ""
fi

# ── Backup existing config ────────────────────────────────
if [ -d "$EWW_DIR" ] && [ ! -L "$EWW_DIR" ]; then
  BACKUP="${EWW_DIR}.bak.$(date +%s)"
  echo "Backing up existing config to $BACKUP"
  mv "$EWW_DIR" "$BACKUP"
fi

# ── Symlink or copy ───────────────────────────────────────
if [ -L "$EWW_DIR" ]; then
  rm "$EWW_DIR"
fi

echo "Linking $SCRIPT_DIR → $EWW_DIR"
ln -sf "$SCRIPT_DIR" "$EWW_DIR"

# ── Set script permissions ────────────────────────────────
echo "Setting script permissions..."
chmod +x "$SCRIPT_DIR"/scripts/*.sh

# ── Create data directory if missing ──────────────────────
mkdir -p "$SCRIPT_DIR/data"
[ ! -f "$SCRIPT_DIR/data/note.txt" ] && echo "" > "$SCRIPT_DIR/data/note.txt"
[ ! -f "$SCRIPT_DIR/data/events.json" ] && echo "[]" > "$SCRIPT_DIR/data/events.json"

# ── Hyprland integration hint ─────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "✓ Installation complete!"
echo ""
echo "Next steps:"
echo ""
echo "  1. Add blur rules to Hyprland:"
echo "     source = ~/.config/eww/hyprland-eww-rules.conf"
echo "     (add this line to ~/.config/hypr/hyprland.conf)"
echo ""
echo "  2. Add keybinds to toggle the dashboard:"
echo '     bind = $mainMod, D, exec, ~/.config/eww/scripts/launch.sh toggle'
echo '     bind = $mainMod SHIFT, Q, exec, ~/.config/eww/scripts/launch.sh powermenu'
echo ""
echo "  3. Auto-start the topbar in hyprland.conf:"
echo "     exec-once = ~/.config/eww/scripts/launch.sh bar"
echo ""
echo "  4. Edit world clock cities:"
echo "     vim ~/.config/eww/data/worldclock.conf"
echo ""
echo "  5. Edit weather location:"
echo '     LOCATION="Boston" in scripts/weather.sh'
echo ""
echo "  6. Launch now:"
echo "     ~/.config/eww/scripts/launch.sh open"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
