#!/usr/bin/env zsh
# Share history between all open zsh sessions.

HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

# Built-in equivalent of bash's sync_history.
# (On macOS this also turns off Terminal's separate per-tab history.)
setopt SHARE_HISTORY
