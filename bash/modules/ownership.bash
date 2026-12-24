# shellcheck shell=bash
# =============================================================================
# ownership.bash
#
# SPDX-License-Identifier: MIT
#
# HETFS Bash configuration ownership and precedence.
# =============================================================================

# --- Precedence --------------------------------------------------------------

__hetfs_bash_requested_precedence=${HETFS_CONFIG_PRECEDENCE:-user}

case $__hetfs_bash_requested_precedence in
  user|hetfs)
    __HETFS_BASH_CONFIG_PRECEDENCE=$__hetfs_bash_requested_precedence
    ;;
  *)
    printf >&2 \
      'HETFS Bash: invalid HETFS_CONFIG_PRECEDENCE=%s; using user.\n' \
      "$__hetfs_bash_requested_precedence"

    __HETFS_BASH_CONFIG_PRECEDENCE=user
    ;;
esac

unset __hetfs_bash_requested_precedence

# --- Definition checks -------------------------------------------------------

# Return success when HETFS may define or replace the specified name.
#
# user:
#   Preserve existing user aliases and functions.
#
# hetfs:
#   Remove conflicting user aliases and functions so HETFS can define them.

__hetfs_bash_can_define() {
  local name=${1-}
  local has_alias=0
  local has_function=0

  [[ -n $name ]] || return 2

  if alias "$name" >/dev/null 2>&1; then
    has_alias=1
  fi

  if declare -F "$name" >/dev/null 2>&1; then
    has_function=1
  fi

  if [[ $__HETFS_BASH_CONFIG_PRECEDENCE == hetfs ]]; then
    if (( has_alias )); then
      unalias "$name" 2>/dev/null || return 1
    fi

    if (( has_function )); then
      unset -f "$name" || return 1
    fi

    return 0
  fi

  (( ! has_alias && ! has_function ))
}

# --- Alias definition --------------------------------------------------------

# Define an alias according to the selected precedence policy.
#
# External executables do not block HETFS aliases. This allows normal shell
# aliases to provide consistent shortcuts over installed commands.

__hetfs_bash_define_alias() {
  if [[ $# -ne 2 ]]; then
    printf >&2 \
      'HETFS Bash: alias definition requires a name and a value.\n'
    return 2
  fi

  local name=$1
  local definition=$2

  if [[ ! $name =~ ^[a-zA-Z0-9_.-]+$ ]]; then
    printf >&2 \
      'HETFS Bash: invalid alias name: %s\n' "$name"
    return 2
  fi

  __hetfs_bash_can_define "$name" || return 0

  # Variables must expand now to construct the dynamic alias.
  # shellcheck disable=SC2139
  alias "$name=$definition"
}
