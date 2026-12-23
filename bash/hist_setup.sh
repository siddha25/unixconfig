#!/usr/bin/env bash
# Share history between all open bash sessions.

HISTFILE="$HOME/.bash_history"
HISTSIZE=10000
HISTFILESIZE=10000

# Append on exit instead of overwriting what other sessions wrote.
# (On macOS this also turns off Terminal's separate per-tab history.)
shopt -s histappend

# Bash 3.2 (macOS) saves nothing on `history -a` if the file is missing or
# empty, so start a new one with a no-op command. (Not a # comment: 3.2 reads
# those as timestamps and skips them.)
[[ -s "$HISTFILE" ]] || (umask 077; echo ': start of history' >> "$HISTFILE")

sync_history()
{
    # Write our new commands, then reload the whole file. `history -n` isn't
    # reliable here: it tracks its place by line count, which `history -a`
    # throws off when another session has written to the file, so commands get
    # skipped and duplicated.
    # Chained so a failed write never clears what's in memory.
    builtin history -a && builtin history -c && builtin history -r
}

# Not exported: child shells would inherit it without the function.
# Only added once, even if this file is sourced again.
export -n PROMPT_COMMAND
case "$PROMPT_COMMAND" in
    *sync_history*) ;;
    *) PROMPT_COMMAND="sync_history${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac
