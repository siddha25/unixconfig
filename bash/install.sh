#!/usr/bin/env bash
# Hooks this repo into ~/.bashrc. Safe to run more than once.

Repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$Repo/common/install_lib.sh"

# Remove the lines added by the old flat layout (~/unixconfig/*_setup.sh).
if [[ -f "$HOME/.bashrc" ]] && grep -Eq '^source ".*/unixconfig/(less|hist|prompt)_setup\.sh"$' "$HOME/.bashrc"; then
  cp "$HOME/.bashrc" "$HOME/.bashrc.unixconfig.bak"
  sed -E -e '/^# For (less|history|prompt)$/d' \
         -e '/^source ".*\/unixconfig\/(less|hist|prompt)_setup\.sh"$/d' \
         "$HOME/.bashrc.unixconfig.bak" > "$HOME/.bashrc"
fi

add_source "$HOME/.bashrc" "$Repo/bash/rc.sh" '# unixconfig'
echo "Installed. Open a new bash shell or run: source ~/.bashrc"
