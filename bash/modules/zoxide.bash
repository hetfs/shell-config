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
#   - Avoid repeated initialization.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_ZOXIDE-} ]] && return 0

# --- Zoxide availability -----------------------------------------------------

# Require an executable, not a shell function or alias named zoxide.
type -P zoxide >/dev/null 2>&1 || return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_BASH_ZOXIDE_LOADED-} ]] && return 0

# --- Native Bash integration -------------------------------------------------

__hetfs_bash_zoxide_initialized=0

# Preserve existing z and zi commands rather than replacing user definitions.
# If either command already exists, skip native initialization intentionally.
if command -v z >/dev/null 2>&1 ||
   command -v zi >/dev/null 2>&1; then
  __hetfs_bash_zoxide_initialized=1
else
  # Generate the native integration.
  if __hetfs_zoxide_init="$(command zoxide init bash 2>/dev/null)" &&
     [[ -n $__hetfs_zoxide_init ]]; then

    # Validate generated Bash syntax before evaluating it.
    if printf '%s\n' "$__hetfs_zoxide_init" | bash -n &&
       eval "$__hetfs_zoxide_init"; then
      __hetfs_bash_zoxide_initialized=1
    else
      printf 'HETFS: Zoxide Bash initialization failed.\n' >&2
    fi
  else
    printf 'HETFS: Unable to generate Zoxide Bash initialization.\n' >&2
  fi
fi

unset __hetfs_zoxide_init

# ---------------------------------------------------------------------------
# Helper commands
# ---------------------------------------------------------------------------

# Add a directory to the zoxide database.
if ! command -v za >/dev/null 2>&1; then
  za() {
    if (( $# > 1 )); then
      printf 'Usage: za [path]\n' >&2
      return 2
    fi

    local path="${1:-$PWD}"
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

    for directory in "${directories[@]}"; do
      [[ -n $directory ]] && (( count += 1 ))
    done

    if (( count == 0 )); then
      printf 'The zoxide database is already empty.\n'
      return 0
    fi

    # Require a terminal so cleanup cannot be confirmed accidentally
    # through a redirected or piped input stream.
    if [[ ! -r /dev/tty ]]; then
      printf 'Cannot confirm database cleanup without a terminal.\n' >&2
      return 1
    fi

    printf 'Remove all %d zoxide database entries? [y/N] ' "$count" >&2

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

# --- Completion marker -------------------------------------------------------

# Mark the module loaded only after successful native initialization
# or an intentional skip because z or zi already exists.
if (( __hetfs_bash_zoxide_initialized )); then
  __HETFS_BASH_ZOXIDE_LOADED=1
fi

unset __hetfs_bash_zoxide_initialized
