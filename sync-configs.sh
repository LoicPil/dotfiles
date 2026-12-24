#!/bin/bash
# Sync Updated Configs Script
# Use this after external installers (like JaKooLit) overwrite your configs.
#   1. Freezes backup symlinks: they get their own copy in dotfiles/backup/<date>
#   2. Moves the new configs from ~/.config to dotfiles and recreates symlinks
# Usage: sync-configs.sh [--dry-run]
set -euo pipefail

DRY_RUN=0
case "${1:-}" in
  "") ;;
  -n|--dry-run) DRY_RUN=1 ;;
  *) echo "Usage: $0 [--dry-run]" >&2; exit 1 ;;
esac

DOTFILES_DIR="$(realpath "$HOME/dotfiles")"
CONFIG_DIR="$HOME/.config"
BACKUP_ROOT="$DOTFILES_DIR/backup"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d_%H%M%S)"

# Directories in ~/.config to manage
CONFIGS=(hypr waybar rofi kitty wlogout swaync wallust btop fastfetch cava Kvantum qt5ct qt6ct swappy)

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

SYNCED=0
FROZEN=0

say() { echo -e "$1${2}${NC}"; }

# Run a command, or only print it in dry-run mode
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "    [dry-run] $*"
  else
    "$@"
  fi
}

# Copy a path of dotfiles into this run's backup folder (only once)
snapshot() {
  local src="$1"
  local dest="$BACKUP_DIR/${src#"$DOTFILES_DIR"/}"
  [ -e "$dest" ] && return 0
  run mkdir -p "$(dirname "$dest")"
  run cp -a "$src" "$dest"
}

# Repoint backup symlinks that still target the live dotfiles
freeze_backup_links() {
  local link target
  for link in "$CONFIG_DIR"/*; do
    [ -L "$link" ] || continue
    case "${link##*/}" in
      *backup*|*back-up*|*.bak) ;;
      *) continue ;;
    esac
    [ -e "$link" ] || continue                       # broken link
    target="$(realpath "$link")"
    case "$target" in
      "$BACKUP_ROOT"/*) continue ;;                  # already frozen
      "$DOTFILES_DIR"/*) ;;
      *) continue ;;                                 # not in dotfiles
    esac

    say "$YELLOW" "🧊 Freezing ${link##*/}"
    snapshot "$target"
    run ln -sfn "$BACKUP_DIR/${target#"$DOTFILES_DIR"/}" "$link"
    FROZEN=1
  done
}

# Replace $2 (in dotfiles) with $1 (the new version), then link $1 -> $2
adopt() {
  local new="$1" dest="$2"
  [ -e "$dest" ] && snapshot "$dest"
  run mkdir -p "$(dirname "$dest")"
  run rm -rf "$dest.new"
  run cp -a "$new" "$dest.new"     # copy first: if this fails, nothing is lost
  run rm -rf "$dest"
  run mv "$dest.new" "$dest"
  run rm -rf "$new"
  run ln -sfn "$dest" "$new"
  SYNCED=1
}

# $1: path in $HOME to check, $2: its place in dotfiles
sync_path() {
  local path="$1" dest="$2"
  local label="${path#"$HOME"/}"

  if [ -L "$path" ]; then
    say "$GREEN" "✓ $label is already a symlink"
  elif [ -e "$path" ]; then
    say "$YELLOW" "📦 Syncing new $label"
    adopt "$path" "$dest"
  elif [ -e "$dest" ]; then
    say "$YELLOW" "⚠ $label is missing. To relink: ln -s '$dest' '$path'"
  else
    say "$BLUE" "- $label doesn't exist"
  fi
}

say "$BLUE" "🔄 Freezing old backup links..."
freeze_backup_links

say "$BLUE" "\n🔄 Syncing configs to dotfiles..."
for name in "${CONFIGS[@]}"; do
  sync_path "$CONFIG_DIR/$name" "$DOTFILES_DIR/$name"
done
for name in .zshrc .zshenv .zprofile; do
  sync_path "$HOME/$name" "$DOTFILES_DIR/zsh/$name"
done

if [ "$DRY_RUN" -eq 1 ]; then
  say "$YELLOW" "\nDry run: nothing was changed."
elif [ "$SYNCED" -eq 1 ] || [ "$FROZEN" -eq 1 ]; then
  say "$GREEN" "\n✅ Done!"
  [ -d "$BACKUP_DIR" ] && say "$BLUE" "📁 Backups in: $BACKUP_DIR"
  say "$YELLOW" "\nNext steps:"
  echo "  cd ~/dotfiles && git status"
else
  say "$GREEN" "\n✅ Nothing to do."
fi
