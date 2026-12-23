# shellcheck shell=bash
# =============================================================================
# zoxide.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize zoxide integration and helper commands for interactive Bash.
#
# Responsibilities:
#   - Initialize zoxide's native Bash integration.
#   - Provide helper commands for managing the zoxide database.
#   - Preserve existing user-defined commands.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_ZOXIDE-} ]] && return 0

# --- zoxide availability -----------------------------------------------------

command -v zoxide >/dev/null 2>&1 || return 0

# --- Native Bash integration -------------------------------------------------

# Preserve existing z and zi commands rather than replacing user definitions.
if ! command -v z >/dev/null 2>&1 &&
   ! command -v zi >/dev/null 2>&1; then

  if __hetfs_zoxide_init="$(zoxide init bash 2>/dev/null)" &&
     [[ -n $__hetfs_zoxide_init ]]; then
    eval "$__hetfs_zoxide_init"
  fi

  unset __hetfs_zoxide_init
fi

# ---------------------------------------------------------------------------
# Helper commands
# ---------------------------------------------------------------------------

# Add a directory to the zoxide database.
if ! command -v za >/dev/null 2>&1; then
  za() {
    local path="${1:-$PWD}"

    if (( $# > 1 )); then
      printf 'Usage: za [path]\n' >&2
      return 2
    fi

    command zoxide add -- "$path"
  }
fi

# Query matching directories.
if ! command -v zq >/dev/null 2>&1; then
  zq() {
    command zoxide query "$@"
  }
fi

# List matching directories.
if ! command -v zl >/dev/null 2>&1; then
  zl() {
    command zoxide query --list "$@"
  }
fi

# Remove a directory from the zoxide database.
if ! command -v zr >/dev/null 2>&1; then
  zr() {
    if (( $# != 1 )); then
      printf 'Usage: zr <path>\n' >&2
      return 2
    fi

    command zoxide remove -- "$1"
  }
fi

# Clear the zoxide database after one confirmation.
if ! command -v zc >/dev/null 2>&1; then
  zc() {
    local output
    local directory
    local answer
    local count=0
    local failed=0
    local -a directories=()

    if ! output="$(command zoxide query --list)"; then
      printf 'Unable to retrieve zoxide database entries.\n' >&2
      return 1
    fi

    if [[ -z $output ]]; then
      printf 'The zoxide database is already empty.\n'
      return 0
    fi

    mapfile -t directories <<< "$output"

    # Ignore empty lines.
    for directory in "${directories[@]}"; do
      [[ -n $directory ]] && (( count += 1 ))
    done

    if (( count == 0 )); then
      printf 'The zoxide database is already empty.\n'
      return 0
    fi

    if [[ ! -t 0 && ! -r /dev/tty ]]; then
      printf 'Cannot confirm database cleanup without a terminal.\n' >&2
      return 1
    fi

    printf 'Remove all %d zoxide database entries? [y/N] ' "$count" >&2

    if [[ -r /dev/tty ]]; then
      IFS= read -r answer </dev/tty || return 1
    else
      IFS= read -r answer || return 1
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
        printf 'Failed to remove zoxide entry: %s\n' "$directory" >&2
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
