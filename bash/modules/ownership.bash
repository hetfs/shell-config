# shellcheck shell=bash
# =============================================================================
# ownership.bash
#
# SPDX-License-Identifier: MIT
#
# HETFS Bash configuration ownership and precedence.
# =============================================================================

# --- Precedence --------------------------------------------------------------

case ${HETFS_CONFIG_PRECEDENCE:-user} in
  user|hetfs)
    __HETFS_BASH_CONFIG_PRECEDENCE=${HETFS_CONFIG_PRECEDENCE:-user}
    ;;
  *)
    printf >&2 \
      'HETFS Bash: invalid HETFS_CONFIG_PRECEDENCE=%s; using user.\n' \
      "$HETFS_CONFIG_PRECEDENCE"
    __HETFS_BASH_CONFIG_PRECEDENCE=user
    ;;
esac

# --- Definition checks -------------------------------------------------------

# Return success when HETFS may define or replace the specified name.
#
# In user mode, existing aliases and functions are preserved.
# In hetfs mode, HETFS takes precedence over both.

__hetfs_bash_can_define() {
  local name=$1
  local kind

  kind=$(type -t "$name" 2>/dev/null) || kind=

  if [[ $__HETFS_BASH_CONFIG_PRECEDENCE == hetfs ]]; then
    case $kind in
      alias)
        unalias "$name" 2>/dev/null || return 1
        ;;
      function)
        unset -f "$name" || return 1
        ;;
    esac

    return 0
  fi

  [[ $kind != alias && $kind != function ]]
}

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

  if [[ ! $name =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
    printf >&2 'HETFS Bash: invalid alias name: %s\n' "$name"
    return 2
  fi

  __hetfs_bash_can_define "$name" || return 0

  alias "$name=$definition"
}
