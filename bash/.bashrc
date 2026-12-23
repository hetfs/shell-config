# shellcheck shell=bash
# =============================================================================
# .bashrc
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash configuration. Safe to source repeatedly.
# No network access, no installation, no destructive operations.
#
# Targets Bash 4.4+ on Linux, macOS, WSL, and Git Bash.
#
# Extension points:
#   - ~/.config/bash/local.bash   sourced at the end if present.
#   - BASHRC_DISABLE=1            set before sourcing to skip loading.
#
# =============================================================================

# --- Interactive guard -------------------------------------------------------

case $- in
  *i*) ;;
  *)   return 0 ;;
esac

# --- Escape hatch ------------------------------------------------------------

if [[ -n ${BASHRC_DISABLE-} ]]; then
  return 0
fi

# --- Version check -----------------------------------------------------------

if (( BASH_VERSINFO[0] < 4 ||
      (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
  printf >&2 '.bashrc: Bash 4.4+ required; found %s.\n' "$BASH_VERSION"
  return 1
fi

# --- Module loader -----------------------------------------------------------

__hetfs_bash_dir="${BASH_SOURCE[0]%/*}"

if [[ $__hetfs_bash_dir == "${BASH_SOURCE[0]}" ]]; then
  __hetfs_bash_dir=.
fi

__hetfs_bash_modules_dir="$__hetfs_bash_dir/modules"

__hetfs_bash_load_module() {
  local module="$1"
  local module_file="$__hetfs_bash_modules_dir/$module"

  if [[ ! -f $module_file || ! -r $module_file ]]; then
    printf >&2 '.bashrc: required module is missing or unreadable: %s\n' \
      "$module_file"
    return 1
  fi

  # shellcheck disable=SC1090
  . "$module_file"
}

# --- Core modules ------------------------------------------------------------

__hetfs_bash_load_module environment.bash || return 1
__hetfs_bash_load_module platform.bash || return 1
__hetfs_bash_load_module path.bash || return 1
__hetfs_bash_load_module options.bash || return 1
__hetfs_bash_load_module history.bash || return 1
__hetfs_bash_load_module completion.bash || return 1

# --- General utilities -------------------------------------------------------

__hetfs_bash_load_module aliases.bash || return 1
__hetfs_bash_load_module functions.bash || return 1

# --- Application aliases -----------------------------------------------------

__hetfs_bash_load_module git-aliases.bash || return 1
__hetfs_bash_load_module docker-aliases.bash || return 1
__hetfs_bash_load_module ssh-aliases.bash || return 1

# --- External integrations ---------------------------------------------------

__hetfs_bash_load_module fzf.bash || return 1
__hetfs_bash_load_module zoxide.bash || return 1
__hetfs_bash_load_module starship.bash || return 1

# --- Prompt ------------------------------------------------------------------

# Starship initialization runs before prompt selection. The native prompt
# module must not replace Starship's prompt when Starship is active.
__hetfs_bash_load_module prompt.bash || return 1

# --- Local overrides ---------------------------------------------------------

if [[ -n ${HOME-} ]]; then
  __hetfs_bash_local="${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash"

  if [[ -r $__hetfs_bash_local ]]; then
    # shellcheck disable=SC1090
    . "$__hetfs_bash_local"
  fi

  unset __hetfs_bash_local
fi

# --- Cleanup -----------------------------------------------------------------

unset __hetfs_bash_dir __hetfs_bash_modules_dir
unset -f __hetfs_bash_load_module
