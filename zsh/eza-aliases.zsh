# HETFS Shell Config — Eza integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Integration controls
# ---------------------------------------------------------------------------

[[ -n ${HETFS_ZSH_DISABLE_EZA-} ]] && return 0

# ---------------------------------------------------------------------------
# Executable discovery
# ---------------------------------------------------------------------------

(( $+commands[eza] )) || return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

if (( ${+_HETFS_ZSH_EZA_INITIALIZED} )); then
  return 0
fi

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

if [[ -z ${EZA_CONFIG_DIR-} && -n ${HOME-} ]]; then
  export EZA_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/eza"
fi

# ---------------------------------------------------------------------------
# Standard directory-listing aliases
# ---------------------------------------------------------------------------

# Preserve existing user-defined aliases and functions.
# The external ls executable does not prevent Eza from owning the alias.

if (( ! $+functions[ls] && ! $+aliases[ls] )); then
  alias ls='eza --icons=auto'
fi

if (( ! $+commands[ll] && ! $+functions[ll] && ! $+aliases[ll] )); then
  alias ll='eza -lh --git --icons=auto'
fi

if (( ! $+commands[la] && ! $+functions[la] && ! $+aliases[la] )); then
  alias la='eza -lah --git --icons=auto'
fi

if (( ! $+commands[l] && ! $+functions[l] && ! $+aliases[l] )); then
  alias l='eza --oneline --icons=auto'
fi

# ---------------------------------------------------------------------------
# Additional Eza commands
# ---------------------------------------------------------------------------

if (( ! $+commands[eza-ls] && ! $+functions[eza-ls] &&
      ! $+aliases[eza-ls] )); then
  function eza-ls {
    command eza --icons=auto "$@"
  }
fi

if (( ! $+commands[lt] && ! $+functions[lt] && ! $+aliases[lt] )); then
  function lt {
    command eza --tree --level=2 --icons=auto "$@"
  }
fi

if (( ! $+commands[treeg] && ! $+functions[treeg] &&
      ! $+aliases[treeg] )); then
  function treeg {
    command eza --tree --git --icons=auto "$@"
  }
fi

if (( ! $+commands[llt] && ! $+functions[llt] &&
      ! $+aliases[llt] )); then
  function llt {
    command eza -lh --git --icons=auto --sort=modified "$@"
  }
fi

if (( ! $+commands[lls] && ! $+functions[lls] &&
      ! $+aliases[lls] )); then
  function lls {
    command eza -lh --git --icons=auto --sort=size "$@"
  }
fi

# List directories only.
if (( ! $+commands[lsd] && ! $+functions[lsd] &&
      ! $+aliases[lsd] )); then
  function lsd {
    command eza -D --icons=auto "$@"
  }
fi

# ---------------------------------------------------------------------------
# Diagnostics
# ---------------------------------------------------------------------------

if (( ! $+commands[eza-info] && ! $+functions[eza-info] &&
      ! $+aliases[eza-info] )); then
  function eza-info {
    emulate -L zsh

    local theme_file
    theme_file="${EZA_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/eza}/theme.yml"

    printf 'Executable: %s\n' "$commands[eza]"
    printf 'Version:    '
    command eza --version

    printf 'Config:     %s\n' "${EZA_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/eza}"
    printf 'Theme:      %s\n' "$theme_file"

    if [[ -f "$theme_file" ]]; then
      print -- 'Theme status: Available'
    else
      print -- 'Theme status: Missing'
    fi
  }
fi

if (( ! $+commands[eza-test] && ! $+functions[eza-test] &&
      ! $+aliases[eza-test] )); then
  function eza-test {
    command eza --icons=auto --git --header "$@"
  }
fi

# ---------------------------------------------------------------------------
# Completion marker
# ---------------------------------------------------------------------------

typeset -g _HETFS_ZSH_EZA_INITIALIZED=1
