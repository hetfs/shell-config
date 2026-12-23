#!/usr/bin/env bash

# HETFS Shell Config — Zsh state provisioning.
# SPDX-License-Identifier: MIT

set -eu

if [[ -z ${HOME:-} || ! -d $HOME ]]; then
  printf 'Error: HOME is unset or does not reference a directory.\n' >&2
  exit 1
fi

state_home="${XDG_STATE_HOME:-$HOME/.local/state}"
state_dir="$state_home/zsh"
history_file="$state_dir/history"
legacy_history="$HOME/.zsh_history"

# Create the state directory with private permissions.
mkdir -p -- "$state_dir"
chmod 700 -- "$state_dir"

# Migrate existing history only when the destination does not exist.
if [[ -f $legacy_history && ! -e $history_file ]]; then
  if cp -p -- "$legacy_history" "$history_file"; then
    chmod 600 -- "$history_file"
    printf 'Migrated Zsh history to: %s\n' "$history_file"
  else
    printf 'Warning: Could not migrate existing Zsh history.\n' >&2
    exit 1
  fi
fi
