# shellcheck shell=bash
# =============================================================================
# zoxide.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize Zoxide integration and helper commands for interactive Bash.
#
# Responsibilities:
#   - Initialize Zoxide's native Bash integration.
#   - Provide helper commands for managing the Zoxide database.
#   - Respect HETFS configuration ownership precedence.
#   - Avoid repeated initialization.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

__hetfs_bash_load_zoxide() {
  # ---------------------------------------------------------------------------
  # Integration controls
  # ---------------------------------------------------------------------------

  [[ -n ${HETFS_BASH_DISABLE_ZOXIDE-} ]] && return 0

  # Require an executable, not an alias or function.
  type -P zoxide >/dev/null 2>&1 || return 0

  # Avoid repeated initialization.
  [[ -n ${__HETFS_BASH_ZOXIDE_LOADED-} ]] && return 0

  # The ownership module must be loaded before this optional module.
  if ! declare -F __hetfs_bash_can_define >/dev/null 2>&1; then
    printf >&2 'HETFS Bash: Zoxide requires ownership.bash.\n'
    return 1
  fi

  # ---------------------------------------------------------------------------
  # Native integration ownership
  # ---------------------------------------------------------------------------

  local native_status=0
  local zoxide_init

  # In user mode, preserve both commands if either name is already defined.
  # Do not invoke the ownership helper here: in hetfs mode it removes existing
  # definitions, and initialization has not yet been validated.
  if [[ ${__HETFS_BASH_CONFIG_PRECEDENCE:-user} == user ]] &&
     { declare -F z >/dev/null 2>&1 ||
       declare -F zi >/dev/null 2>&1 ||
       alias z >/dev/null 2>&1 ||
       alias zi >/dev/null 2>&1; }; then
    native_status=2
  else
    # Generate initialization code before changing existing definitions.
    if ! zoxide_init="$(command zoxide init bash 2>/dev/null)" ||
       [[ -z $zoxide_init ]]; then
      printf >&2 \
        'HETFS Bash: unable to generate Zoxide initialization.\n'
      native_status=1

    elif ! printf '%s\n' "$zoxide_init" | command bash -n; then
      printf >&2 \
        'HETFS Bash: generated Zoxide initialization is invalid.\n'
      native_status=1

    else
      # Apply HETFS ownership only after successful generation and validation.
      if ! __hetfs_bash_can_define z ||
         ! __hetfs_bash_can_define zi; then
        printf >&2 \
          'HETFS Bash: unable to claim Zoxide command ownership.\n'
        native_status=1

      elif ! eval "$zoxide_init"; then
        printf >&2 \
          'HETFS Bash: Zoxide initialization failed.\n'
        native_status=1
      fi
    fi
  fi

  # ---------------------------------------------------------------------------
  # Helper commands
  # ---------------------------------------------------------------------------

  # Add a directory to the Zoxide database.
  if __hetfs_bash_can_define za; then
    za() {
      if (( $# > 1 )); then
        printf 'Usage: za [path]\n' >&2
        return 2
      fi

      local path=${1:-$PWD}
      command zoxide add -- "$path"
    }
  fi

  # Query matching directories.
  if __hetfs_bash_can_define zq; then
    zq() {
      command zoxide query "$@"
    }
  fi

  # List matching directories.
  if __hetfs_bash_can_define zl; then
    zl() {
      command zoxide query --list "$@"
    }
  fi

  # Remove a directory from the Zoxide database.
  if __hetfs_bash_can_define zr; then
    zr() {
      if (( $# != 1 )); then
        printf 'Usage: zr <path>\n' >&2
        return 2
      fi

      command zoxide remove -- "$1"
    }
  fi

  # Clear the Zoxide database after explicit terminal confirmation.
  if __hetfs_bash_can_define zc; then
    zc() {
      local output
      local directory
      local answer
      local count=0
      local failed=0
      local -a directories=()

      if ! output="$(command zoxide query --list)"; then
        printf 'Unable to retrieve Zoxide database entries.\n' >&2
        return 1
      fi

      if [[ -z $output ]]; then
        printf 'The Zoxide database is already empty.\n'
        return 0
      fi

      mapfile -t directories <<< "$output"

      for directory in "${directories[@]}"; do
        [[ -n $directory ]] && (( count += 1 ))
      done

      if (( count == 0 )); then
        printf 'The Zoxide database is already empty.\n'
        return 0
      fi

      # Require an available terminal for destructive confirmation.
      if [[ ! -r /dev/tty ]]; then
        printf 'Cannot confirm database cleanup without a terminal.\n' >&2
        return 1
      fi

      printf 'Remove all %d Zoxide database entries? [y/N] ' "$count" >&2

      if ! IFS= read -r answer </dev/tty; then
        return 1
      fi

      case $answer in
        [yY]|[yY][eE][sS])
          ;;
        *)
          printf 'Zoxide database cleanup cancelled.\n'
          return 0
          ;;
      esac

      for directory in "${directories[@]}"; do
        [[ -n $directory ]] || continue

        if ! command zoxide remove -- "$directory"; then
          printf 'Failed to remove Zoxide entry: %s\n' "$directory" >&2
          failed=1
        fi
      done

      if (( failed )); then
        printf 'Zoxide database cleanup completed with errors.\n' >&2
        return 1
      fi

      printf 'Zoxide database cleared.\n'
    }
  fi

  # ---------------------------------------------------------------------------
  # Completion marker
  # ---------------------------------------------------------------------------

  # Native initialization is resolved when:
  #   0 = initialization succeeded.
  #   2 = existing user definitions were intentionally preserved.
  #
  # Generation, validation, ownership, and evaluation failures remain
  # retryable.
  if (( native_status == 0 || native_status == 2 )); then
    __HETFS_BASH_ZOXIDE_LOADED=1
  fi

  return 0
}

__hetfs_bash_load_zoxide
__hetfs_bash_zoxide_status=$?

unset -f __hetfs_bash_load_zoxide
unset __hetfs_bash_zoxide_status

return 0
