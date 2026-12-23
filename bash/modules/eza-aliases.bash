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
#   - Provide the shared HETFS eza command interface.
#   - Preserve existing user-defined commands.
#   - Respect XDG configuration conventions.
#   - Avoid repeated initialization.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_EZA-} ]] && return 0

# --- Executable discovery ----------------------------------------------------

__hetfs_eza_bin="$(type -P eza 2>/dev/null)" || return 0
[[ -n $__hetfs_eza_bin ]] || return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_BASH_EZA_INITIALIZED-} ]] && {
  unset __hetfs_eza_bin
  return 0
}

# --- Configuration -----------------------------------------------------------

if [[ -z ${EZA_CONFIG_DIR-} && -n ${HOME-} ]]; then
  EZA_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/eza"
  export EZA_CONFIG_DIR
fi

# --- Command helpers ---------------------------------------------------------

# List directory contents with icons.
if ! command -v eza-ls >/dev/null 2>&1; then
  eza-ls() {
    command "$__hetfs_eza_bin" --icons "$@"
  }
fi

# Long listing with Git status.
if ! command -v ll >/dev/null 2>&1; then
  ll() {
    command "$__hetfs_eza_bin" -lh --git --icons "$@"
  }
fi

# Long listing including hidden files.
if ! command -v la >/dev/null 2>&1; then
  la() {
    command "$__hetfs_eza_bin" -lah --git --icons "$@"
  }
fi

# Tree view limited to two levels.
if ! command -v lt >/dev/null 2>&1; then
  lt() {
    command "$__hetfs_eza_bin" --tree --level=2 --icons "$@"
  }
fi

# Tree view with Git status.
if ! command -v treeg >/dev/null 2>&1; then
  treeg() {
    command "$__hetfs_eza_bin" --tree --git --icons "$@"
  }
fi

# Long listing sorted by modification time.
if ! command -v llt >/dev/null 2>&1; then
  llt() {
    command "$__hetfs_eza_bin" -lh --git --icons --sort=modified "$@"
  }
fi

# Long listing sorted by size.
if ! command -v lls >/dev/null 2>&1; then
  lls() {
    command "$__hetfs_eza_bin" -lh --git --icons --sort=size "$@"
  }
fi

# List directories only.
if ! command -v lsd >/dev/null 2>&1; then
  lsd() {
    command "$__hetfs_eza_bin" -D --icons "$@"
  }
fi

# Display eza installation and configuration information.
if ! command -v eza-info >/dev/null 2>&1; then
  eza-info() {
    local theme_file

    theme_file="${EZA_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/eza}/theme.yml"

    printf 'Executable: %s\n' "$__hetfs_eza_bin"
    printf 'Version:    '
    command "$__hetfs_eza_bin" --version

    printf 'Config:     %s\n' "${EZA_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/eza}"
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
    command "$__hetfs_eza_bin" --icons --git --header "$@"
  }
fi

# --- Completion marker -------------------------------------------------------

__HETFS_BASH_EZA_INITIALIZED=1

unset __hetfs_eza_bin
