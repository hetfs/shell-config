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
#   - Preserve existing user-defined commands.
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

# Preserve existing user-defined aliases and functions.
# The standard external ls executable does not prevent Eza integration.

if ! alias ls >/dev/null 2>&1 &&
   ! declare -F ls >/dev/null 2>&1; then
  alias ls='eza --icons=auto'
fi

if ! command -v ll >/dev/null 2>&1; then
  alias ll='eza --icons=auto --long --header --group-directories-first'
fi

if ! command -v la >/dev/null 2>&1; then
  alias la='eza --icons=auto --long --header --group-directories-first --all'
fi

if ! command -v l >/dev/null 2>&1; then
  alias l='eza --icons=auto --oneline'
fi

# --- Command helpers ---------------------------------------------------------

# List directory contents with icons.
if ! command -v eza-ls >/dev/null 2>&1; then
  eza-ls() {
    command eza --icons "$@"
  }
fi

# Tree view limited to two levels.
if ! command -v lt >/dev/null 2>&1; then
  lt() {
    command eza --tree --level=2 --icons "$@"
  }
fi

# Tree view with Git status.
if ! command -v treeg >/dev/null 2>&1; then
  treeg() {
    command eza --tree --git --icons "$@"
  }
fi

# Long listing sorted by modification time.
if ! command -v llt >/dev/null 2>&1; then
  llt() {
    command eza -lh --git --icons --sort=modified "$@"
  }
fi

# Long listing sorted by size.
if ! command -v lls >/dev/null 2>&1; then
  lls() {
    command eza -lh --git --icons --sort=size "$@"
  }
fi

# List directories only.
if ! command -v lsd >/dev/null 2>&1; then
  lsd() {
    command eza -D --icons "$@"
  }
fi

# Display Eza installation and configuration information.
if ! command -v eza-info >/dev/null 2>&1; then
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

# Run a diagnostic listing.
if ! command -v eza-test >/dev/null 2>&1; then
  eza-test() {
    command eza --icons --git --header "$@"
  }
fi

# --- Completion marker -------------------------------------------------------

__HETFS_BASH_EZA_INITIALIZED=1
