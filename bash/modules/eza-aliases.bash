# shellcheck shell=bash
# =============================================================================
# eza-aliases.bash
#
# SPDX-License-Identifier: MIT
#
# Native Bash integration for eza.
#
# Responsibilities:
#   - Detect the eza executable.
#   - Provide Eza listing aliases.
#   - Provide additional Eza helper commands.
#   - Respect XDG configuration conventions.
#   - Respect HETFS configuration precedence.
#   - Avoid repeated initialization.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_EZA-} ]] && return 0

# --- Executable discovery ----------------------------------------------------

type -P eza >/dev/null 2>&1 || return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_BASH_EZA_INITIALIZED-} ]] && return 0

# --- Configuration -----------------------------------------------------------

if [[ -z ${EZA_CONFIG_DIR-} && -n ${HOME-} ]]; then
  EZA_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/eza"
  export EZA_CONFIG_DIR
fi

# --- Listing aliases ---------------------------------------------------------

__hetfs_bash_define_alias ls 'eza --icons=auto'

__hetfs_bash_define_alias ll \
  'eza --icons=auto --long --header --group-directories-first'

__hetfs_bash_define_alias la \
  'eza --icons=auto --long --header --group-directories-first --all'

__hetfs_bash_define_alias l 'eza --icons=auto --oneline'

# --- Command helpers ---------------------------------------------------------

if __hetfs_bash_can_define eza-ls; then
  eza-ls() {
    command eza --icons "$@"
  }
fi

if __hetfs_bash_can_define lt; then
  lt() {
    command eza --tree --level=2 --icons "$@"
  }
fi

if __hetfs_bash_can_define treeg; then
  treeg() {
    command eza --tree --git --icons "$@"
  }
fi

if __hetfs_bash_can_define llt; then
  llt() {
    command eza -lh --git --icons --sort=modified "$@"
  }
fi

if __hetfs_bash_can_define lls; then
  lls() {
    command eza -lh --git --icons --sort=size "$@"
  }
fi

if __hetfs_bash_can_define lsd; then
  lsd() {
    command eza -D --icons "$@"
  }
fi

if __hetfs_bash_can_define eza-info; then
  eza-info() {
    local eza_bin
    local config_dir
    local theme_file

    eza_bin="$(type -P eza)" || return 1
    config_dir="${EZA_CONFIG_DIR:-${XDG_CONFIG_HOME:-${HOME:-$PWD}/.config}/eza}"
    theme_file="$config_dir/theme.yml"

    printf 'Executable: %s\n' "$eza_bin"
    printf 'Version:    '

    command eza --version || return 1

    printf 'Config:     %s\n' "$config_dir"
    printf 'Theme:      %s\n' "$theme_file"

    if [[ -f $theme_file ]]; then
      printf 'Theme status: Available\n'
    else
      printf 'Theme status: Missing\n'
    fi
  }
fi

if __hetfs_bash_can_define eza-test; then
  eza-test() {
    command eza --icons --git --header "$@"
  }
fi

# --- Completion marker -------------------------------------------------------

__HETFS_BASH_EZA_INITIALIZED=1
