# HETFS Shell Config — eza integration.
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
# Command helpers
# ---------------------------------------------------------------------------

# List directory contents with icons.
if (( ! $+commands[eza-ls] && ! $+functions[eza-ls] &&
      ! $+aliases[eza-ls] )); then
  function eza-ls {
    command eza --icons "$@"
  }
fi

# Long listing with Git status.
if (( ! $+commands[ll] && ! $+functions[ll] && ! $+aliases[ll] )); then
  function ll {
    command eza -lh --git --icons "$@"
  }
fi

# Long listing including hidden files.
if (( ! $+commands[la] && ! $+functions[la] && ! $+aliases[la] )); then
  function la {
    command eza -lah --git --icons "$@"
  }
fi

# Tree view limited to two levels.
if (( ! $+commands[lt] && ! $+functions[lt] && ! $+aliases[lt] )); then
  function lt {
    command eza --tree --level=2 --icons "$@"
  }
fi

# Tree view with Git status.
if (( ! $+commands[treeg] && ! $+functions[treeg] &&
      ! $+aliases[treeg] )); then
  function treeg {
    command eza --tree --git --icons "$@"
  }
fi

# Long listing sorted by modification time.
if (( ! $+commands[llt] && ! $+functions[llt] && ! $+aliases[llt] )); then
  function llt {
    command eza -lh --git --icons --sort=modified "$@"
  }
fi

# Long listing sorted by size.
if (( ! $+commands[lls] && ! $+functions[lls] && ! $+aliases[lls] )); then
  function lls {
    command eza -lh --git --icons --sort=size "$@"
  }
fi

# List directories only.
if (( ! $+commands[lsd] && ! $+functions[lsd] && ! $+aliases[lsd] )); then
  function lsd {
    command eza -D --icons "$@"
  }
fi

# Display eza installation and configuration information.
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

# Run a diagnostic listing.
if (( ! $+commands[eza-test] && ! $+functions[eza-test] &&
      ! $+aliases[eza-test] )); then
  function eza-test {
    command eza --icons --git --header "$@"
  }
fi

# ---------------------------------------------------------------------------
# Completion marker
# ---------------------------------------------------------------------------

typeset -g _HETFS_ZSH_EZA_INITIALIZED=1
