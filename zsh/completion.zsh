# HETFS Shell Config — native Zsh completion.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Completion initialization
# ---------------------------------------------------------------------------

() {
  # Avoid changing styles or reinitializing completion when this module has
  # already completed successfully.
  if (( ${+_HETFS_ZSH_COMPLETION_INITIALIZED} )); then
    return 0
  fi

  # -------------------------------------------------------------------------
  # Completion styles
  # -------------------------------------------------------------------------
  #
  # Apply HETFS defaults only when no matching style is already configured.
  # This preserves styles defined by the user or another configuration.

  if ! zstyle -L ':completion:*' menu >/dev/null 2>&1; then
    zstyle ':completion:*' menu select
  fi

  if ! zstyle -L ':completion:*' matcher-list >/dev/null 2>&1; then
    zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
  fi

  # -------------------------------------------------------------------------
  # Existing completion detection
  # -------------------------------------------------------------------------
  #
  # compdef alone is not sufficient evidence of initialization because it
  # may exist as an autoloaded function.
  #
  # compinit initializes the _comps associative array and defines compdef.

  if (( ${+_comps} && ${+functions[compdef]} )); then
    typeset -g _HETFS_ZSH_COMPLETION_INITIALIZED=1
    return 0
  fi

  # -------------------------------------------------------------------------
  # Native completion initialization
  # -------------------------------------------------------------------------

  autoload -Uz compinit

  # Ignore insecure completion directories and files.
  #
  # This prevents compinit from prompting for interactive confirmation.
  # Insecure entries are excluded rather than trusted or loaded.
  #
  # Use an existing writable XDG cache directory. Never create directories
  # during shell startup.

  if [[ -n ${XDG_CACHE_HOME-} &&
        -d "$XDG_CACHE_HOME/zsh" &&
        -w "$XDG_CACHE_HOME/zsh" ]]; then
    compinit -i -d "$XDG_CACHE_HOME/zsh/zcompdump" || return 1
  else
    # Disable dump-file usage when the cache directory is unavailable.
    compinit -i -D || return 1
  fi

  # Mark completion initialized only after successful initialization.
  typeset -g _HETFS_ZSH_COMPLETION_INITIALIZED=1

  return 0
}
