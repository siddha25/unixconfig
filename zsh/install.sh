#!/usr/bin/env bash
# Hooks this repo into .zshrc. Safe to run more than once.

Repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$Repo/common/install_lib.sh"

add_source "${ZDOTDIR:-$HOME}/.zshrc" "$Repo/zsh/rc.sh" '# unixconfig'
echo "Installed. Open a new zsh shell or run: source ~/.zshrc"
