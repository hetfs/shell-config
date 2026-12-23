# HETFS Shell Config — native Zsh completion.
# SPDX-License-Identifier: MIT

# --- Completion styles -------------------------------------------------------

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- Idempotency -------------------------------------------------------------

if (( ${+_HETFS_ZSH_COMPLETION_INITIALIZED} )); then
  return 0
fi

# Respect completion initialized by another configuration.
if (( ${+functions[compdef]} )); then
  typeset -g _HETFS_ZSH_COMPLETION_INITIALIZED=1
  return 0
fi

# --- Completion initialization ----------------------------------------------

autoload -Uz compinit

if [[ -n ${XDG_CACHE_HOME-} &&
      -d "$XDG_CACHE_HOME/zsh" &&
      -w "$XDG_CACHE_HOME/zsh" ]]; then
  compinit -d "$XDG_CACHE_HOME/zsh/zcompdump" || return 1
else
  compinit -D || return 1
fi

_HETFS_ZSH_COMPLETION_INITIALIZED=1
