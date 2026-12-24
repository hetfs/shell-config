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
#   - Respect HETFS configuration ownership precedence.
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

# The ownership module is loaded by .bashrc before optional integrations.
if ! declare -F __hetfs_bash_can_define >/dev/null 2>&1; then
  printf >&2 'HETFS Bash: Zoxide requires ownership.bash.\n'
  return 1
fi

# --- Native Bash integration -------------------------------------------------

__hetfs_bash_zoxide_initialize() {
  local zoxide_init

  # Preserve existing z/zi definitions in user mode. In hetfs mode,
  # remove both conflicts before evaluating the generated integration.
  if ! __hetfs_bash_can_define z ||
     ! __hetfs_bash_can_define zi; then
    return 2
  fi

  if ! zoxide_init="$(command zoxide init bash 2>/dev/null)" ||
     [[ -z $zoxide_init ]]; then
    printf >&2 'HETFS: Unable to generate Zoxide Bash initialization.\n'
    return 1
  fi

  if ! printf '%s\n' "$zoxide_init" | command bash -n; then
    printf >&2 'HETFS: Generated Zoxide Bash initialization is invalid.\n'
    return 1
  fi

  if ! eval "$zoxide_init"; then
    printf >&2 'HETFS: Zoxide Bash initialization failed.\n'
    return 1
  fi

  return 0
}

if __hetfs_bash_zoxide_initialize; then
  __HETFS_BASH_ZOXIDE_NATIVE_INITIALIZED=1
else
  __hetfs_bash_zoxide_status=$?

  if (( __hetfs_bash_zoxide_status == 1 )); then
    :
  fi
fi

unset -f __hetfs_bash_zoxide_initialize
unset __hetfs_bash_zoxide_status

# --- Helper commands ---------------------------------------------------------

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

# Clear the Zoxide database after one explicit terminal confirmation.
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

# --- Completion marker -------------------------------------------------------

# Mark the module loaded after its integration and helper registration pass.
__HETFS_BASH_ZOXIDE_LOADED=1

return 0
