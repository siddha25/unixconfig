#!/usr/bin/env bash
# Sets up a Mac like the main one: apps, zsh, fzf, Karabiner, Zed, window and
# trackpad settings. Safe to run more than once. Replaced files are backed up.
#
#   bash ~/unixconfig/mac/setup.sh          everything except dev tools
#   bash ~/unixconfig/mac/setup.sh --dev    also install dev tools

set -euo pipefail

Mac="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Repo="$(dirname "$Mac")"
Backup="$HOME/Documents/mac-setup-backup/$(date +%Y%m%d-%H%M%S)"
Zshrc="${ZDOTDIR:-$HOME}/.zshrc"
Failed=""
Dev=""

case "${1:-}" in
  "") ;;
  --dev) Dev=1 ;;
  *) echo "usage: setup.sh [--dev]" >&2; exit 2 ;;
esac

[ "$(uname)" = Darwin ] || { echo "This script is for macOS." >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Run this without sudo." >&2; exit 1; }

step() { printf '\n==> %s\n' "$*"; }

# put SRC DEST: copy a file, backing up a different existing one first.
put()
{
  if [ -f "$2" ]; then
    cmp -s "$1" "$2" && return 0
    mkdir -p "$Backup"
    cp -p "$2" "$Backup/$(basename "$(dirname "$2")")-$(basename "$2")"
  fi
  mkdir -p "$(dirname "$2")"
  cp "$1" "$2"
  echo "installed $2"
}

# backup_domain NAME: save a preferences domain, if it exists.
backup_domain()
{
  mkdir -p "$Backup"
  defaults export "$1" "$Backup/$1.plist" 2>/dev/null || true
}

formula()
{
  brew list --formula "$1" >/dev/null 2>&1 || brew install "$1" || Failed="$Failed $1"
}

# cask NAME APP: skip apps that are already there, however they were installed.
cask()
{
  [ -d "/Applications/$2.app" ] || brew install --cask "$1" || Failed="$Failed $1"
}

step "Homebrew"
find_brew()
{
  command -v brew || ls /opt/homebrew/bin/brew /usr/local/bin/brew 2>/dev/null | head -1
}
Brew="$(find_brew || true)"
if [ -z "$Brew" ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  Brew="$(find_brew || true)"
fi
[ -n "$Brew" ] || { echo "Homebrew is not installed; stopping." >&2; exit 1; }
eval "$("$Brew" shellenv)"

step "Apps"
formula fzf
cask karabiner-elements Karabiner-Elements
cask zed Zed
cask alt-tab AltTab
cask rectangle Rectangle
cask visual-studio-code "Visual Studio Code"

if [ -n "$Dev" ]; then
  step "Dev tools"
  for f in cmake colima docker docker-buildx docker-compose mactop ninja nvm \
           pkgconf prek python@3.12 rustup uv; do
    formula "$f"
  done
fi

step "Shell"
if [ -f "$Zshrc" ]; then
  mkdir -p "$Backup"
  cp -p "$Zshrc" "$Backup/zshrc"
fi
bash "$Repo/zsh/install.sh"
if ! grep -Fq '# mac/setup.sh' "$Zshrc"; then
  cat >> "$Zshrc" <<RC

# mac/setup.sh
eval "\$("$Brew" shellenv)"
command -v fzf >/dev/null && source <(fzf --zsh)
RC
fi
if [ -n "$Dev" ] && ! grep -Fq 'NVM_DIR' "$Zshrc"; then
  cat >> "$Zshrc" <<'RC'
export PATH="$HOMEBREW_PREFIX/opt/rustup/bin:$HOME/.cargo/bin:$PATH"
export NVM_DIR="$HOME/.nvm"
mkdir -p "$NVM_DIR"
[ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && source "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
RC
fi

step "Karabiner and Zed"
put "$Mac/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
put "$Mac/zed/settings.json" "$HOME/.config/zed/settings.json"
put "$Mac/zed/keymap.json" "$HOME/.config/zed/keymap.json"
put "$Mac/zed/themes/darker-dark-plus.json" "$HOME/.config/zed/themes/darker-dark-plus.json"
put "$Mac/US No Option Characters.keylayout" \
    "$HOME/Library/Keyboard Layouts/US No Option Characters.keylayout"

step "macOS, Rectangle and AltTab settings"
for d in com.apple.symbolichotkeys com.knollsoft.Rectangle com.lwouis.alt-tab-macos \
         com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad \
         com.apple.HIToolbox com.apple.dock; do
  backup_domain "$d"
done

defaults import com.apple.symbolichotkeys "$Mac/symbolichotkeys.plist"

defaults write com.knollsoft.Rectangle allowAnyShortcut -bool true
defaults write com.knollsoft.Rectangle alternateDefaultShortcuts -bool true
defaults write com.knollsoft.Rectangle subsequentExecutionMode -int 1

defaults write com.lwouis.alt-tab-macos appearanceSize -string 0
defaults write com.lwouis.alt-tab-macos previewFocusedWindow -string false

for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "$d" TrackpadThreeFingerDrag -bool true
  defaults write "$d" TrackpadThreeFingerHorizSwipeGesture -int 0
  defaults write "$d" TrackpadThreeFingerVertSwipeGesture -int 0
  defaults write "$d" TrackpadFourFingerHorizSwipeGesture -int 2
  defaults write "$d" TrackpadFourFingerVertSwipeGesture -int 2
done

defaults write -g com.apple.swipescrolldirection -bool false
defaults write -g AppleInterfaceStyle -string Dark
defaults write com.apple.HIToolbox AppleFnUsageType -int 0
defaults write com.apple.dock show-recents -bool false

step "Finished"
[ ! -d "$Backup" ] || echo "Previous settings are saved in $Backup"
cat <<'DONE'

Do these by hand (macOS does not allow a script to):
  1. Log out and back in.
  2. Open Karabiner-Elements and approve everything it asks for.
     The keyboard shortcuts do nothing until then.
  3. System Settings > Keyboard > Input Sources > Edit > + > Others:
     add "US No Option Characters" and select it.
  4. Open AltTab and Rectangle, and approve their permissions.
DONE

if [ -n "$Failed" ]; then
  printf '\nThese did not install:%s\nRun this script again to retry.\n' "$Failed" >&2
  exit 1
fi
