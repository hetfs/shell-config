# shellcheck shell=bash
# =============================================================================
# .bashrc
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash configuration.
#
# Targets Bash 4.4+ on Linux, macOS, WSL, and MSYS environments.
#
# Extension points:
#   - ~/.config/bash/local.bash
#   - HETFS_BASH_DISABLE=1
#   - HETFS_CONFIG_PRECEDENCE=user|hetfs
#
# =============================================================================

# ---------------------------------------------------------------------------
# Interactive boundary
# ---------------------------------------------------------------------------

case $- in
  *i*) ;;
  *) return 0 ;;
esac

# ---------------------------------------------------------------------------
# Escape hatch
# ---------------------------------------------------------------------------

if [[ -n ${HETFS_BASH_DISABLE-} || -n ${BASHRC_DISABLE-} ]]; then
  return 0
fi

# ---------------------------------------------------------------------------
# Bash version
# ---------------------------------------------------------------------------

if (( BASH_VERSINFO[0] < 4 ||
      (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
  printf >&2 '.bashrc: Bash 4.4+ required; found %s.\n' "$BASH_VERSION"
  return 1
fi

# ---------------------------------------------------------------------------
# Module paths
# ---------------------------------------------------------------------------

__hetfs_bash_dir="${BASH_SOURCE[0]%/*}"

if [[ $__hetfs_bash_dir == "${BASH_SOURCE[0]}" ]]; then
  __hetfs_bash_dir=.
fi

__hetfs_bash_modules_dir="$__hetfs_bash_dir/modules"

if [[ ! -d $__hetfs_bash_modules_dir || ! -r $__hetfs_bash_modules_dir ]]; then
  printf >&2 '.bashrc: modules directory missing or unreadable: %s\n' \
    "$__hetfs_bash_modules_dir"
  unset __hetfs_bash_dir
  unset __hetfs_bash_modules_dir
  return 1
fi

# ---------------------------------------------------------------------------
# Module sourcing
# ---------------------------------------------------------------------------

# Sources a single module file with alias expansion temporarily disabled.
# Returns the module's exit status. Alias expansion is restored to its
# prior state regardless of outcome.
__hetfs_bash_source_module() {
  local module_file="$1"
  local aliases_were_enabled=0
  local rc=0

  if shopt -q expand_aliases; then
    aliases_were_enabled=1
  fi

  # Prevent pre-existing aliases from expanding while Bash parses
  # the module file.
  shopt -u expand_aliases

  # shellcheck disable=SC1090
  . "$module_file" || rc=$?

  if (( aliases_were_enabled )); then
    shopt -s expand_aliases
  fi

  return "$rc"
}

# Loads a required module. Failure aborts .bashrc.
__hetfs_bash_load_module() {
  local module="$1"
  local module_file="$__hetfs_bash_modules_dir/$module"

  if [[ ! -f $module_file || ! -r $module_file ]]; then
    printf >&2 '.bashrc: required module is missing or unreadable: %s\n' \
      "$module_file"
    return 1
  fi

  if ! __hetfs_bash_source_module "$module_file"; then
    printf >&2 '.bashrc: required module failed to load: %s\n' \
      "$module_file"
    return 1
  fi
}

# Loads an optional module. Missing files are skipped silently;
# runtime failures are reported but do not abort .bashrc.
__hetfs_bash_load_optional_module() {
  local module="$1"
  local module_file="$__hetfs_bash_modules_dir/$module"

  [[ -f $module_file && -r $module_file ]] || return 0

  if ! __hetfs_bash_source_module "$module_file"; then
    printf >&2 '.bashrc: optional module failed to load: %s\n' \
      "$module_file"
  fi

  return 0
}

# ---------------------------------------------------------------------------
# Configuration ownership
# ---------------------------------------------------------------------------

__hetfs_bash_load_module ownership.bash || return 1

# ---------------------------------------------------------------------------
# Core modules
# ---------------------------------------------------------------------------

__hetfs_bash_load_module environment.bash || return 1
__hetfs_bash_load_module editor.bash || return 1
__hetfs_bash_load_module platform.bash || return 1
__hetfs_bash_load_module path.bash || return 1
__hetfs_bash_load_module options.bash || return 1
__hetfs_bash_load_module history.bash || return 1
__hetfs_bash_load_module completion.bash || return 1

# ---------------------------------------------------------------------------
# General utilities
# ---------------------------------------------------------------------------

__hetfs_bash_load_module aliases.bash || return 1
__hetfs_bash_load_module functions.bash || return 1

# ---------------------------------------------------------------------------
# Optional application aliases
# ---------------------------------------------------------------------------

__hetfs_bash_load_optional_module eza-aliases.bash
__hetfs_bash_load_optional_module git-aliases.bash
__hetfs_bash_load_optional_module docker-aliases.bash
__hetfs_bash_load_optional_module ssh-aliases.bash

# ---------------------------------------------------------------------------
# Optional integrations
# ---------------------------------------------------------------------------

__hetfs_bash_load_optional_module fzf.bash
__hetfs_bash_load_optional_module zoxide.bash
__hetfs_bash_load_optional_module starship.bash

# ---------------------------------------------------------------------------
# Native prompt
# ---------------------------------------------------------------------------

__hetfs_bash_load_module prompt.bash || return 1

# ---------------------------------------------------------------------------
# Local overrides
# ---------------------------------------------------------------------------

if [[ -n ${HOME-} ]]; then
  __hetfs_bash_local="${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash"

  if [[ -r $__hetfs_bash_local ]]; then
    # shellcheck disable=SC1090
    if ! . "$__hetfs_bash_local"; then
      printf >&2 '.bashrc: local configuration failed: %s\n' \
        "$__hetfs_bash_local"
    fi
  fi
fi

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

unset __hetfs_bash_dir
unset __hetfs_bash_modules_dir
unset __hetfs_bash_local

unset -f __hetfs_bash_source_module
unset -f __hetfs_bash_load_module
unset -f __hetfs_bash_load_optional_module
