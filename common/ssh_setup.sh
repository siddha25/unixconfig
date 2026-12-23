#!/usr/bin/env bash

# ssh-init [ssh options] [user@]host
# Installs your public key on a host (ssh-copy-id), then logs in with that key.
# Uses the key given with -i, else the host's IdentityFile, else asks.
ssh-init()
{
  local arg file key=""

  if [ $# -eq 0 ]; then
    echo "usage: ssh-init [-i private_key] [-p port] [-o option] [user@]host" >&2
    return 2
  fi

  # Key given explicitly: both commands understand -i.
  for arg in "$@"; do
    case "$arg" in
      -i*) ssh-copy-id "$@" && ssh "$@"; return ;;
    esac
  done

  # First key ssh would try for this host that actually exists.
  while read -r file; do
    file="${file/#\~/$HOME}"
    if [ -f "$file.pub" ]; then
      key="$file"
      break
    fi
  done < <(ssh -G "$@" 2>/dev/null </dev/null | sed -n 's/^identityfile //p')

  if [ -z "$key" ]; then
    if ! find "$HOME/.ssh" -maxdepth 1 -name '*.pub' 2>/dev/null | grep -q .; then
      echo "ssh-init: no public keys in ~/.ssh; create one with ssh-keygen" >&2
      return 1
    fi

    echo "No key is configured for this host. Which one should it use?" >&2
    select file in "$HOME"/.ssh/*.pub; do
      [ -n "$file" ] && break
    done
    [ -n "$file" ] || return 1
    key="${file%.pub}"
    echo "To use plain ssh next time, set 'IdentityFile $key' for this host in ~/.ssh/config" >&2
  fi

  ssh-copy-id -i "$key.pub" "$@" && ssh -i "$key" "$@"
}
