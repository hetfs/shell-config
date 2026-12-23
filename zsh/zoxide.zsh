# HETFS Shell Config — Zoxide integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Integration controls
# ---------------------------------------------------------------------------

# Allow users to disable Zoxide integration.
[[ -n ${HETFS_ZSH_DISABLE_ZOXIDE-} ]] && return 0

# Require an available Zoxide executable.
(( $+commands[zoxide] )) || return 0

# Avoid repeated initialization and helper registration.
(( ${+_HETFS_ZSH_ZOXIDE_LOADED} )) && return 0

# ---------------------------------------------------------------------------
# Native Zsh integration
# ---------------------------------------------------------------------------

_hetfs_zoxide_initialized=0

# Preserve existing z and zi commands rather than replacing user definitions.
# If either command exists, skip native initialization intentionally.
if (( $+commands[z] || $+functions[z] || $+aliases[z] ||
      $+commands[zi] || $+functions[zi] || $+aliases[zi] )); then
  _hetfs_zoxide_initialized=1
else
  typeset _hetfs_zoxide_init

  # Generate the native integration.
  if _hetfs_zoxide_init="$(command zoxide init zsh 2>/dev/null)" &&
     [[ -n "$_hetfs_zoxide_init" ]]; then

    # Validate generated Zsh syntax before evaluating it.
    if print -r -- "$_hetfs_zoxide_init" | command zsh -n &&
       eval "$_hetfs_zoxide_init"; then
      _hetfs_zoxide_initialized=1
    else
      print -u2 -- 'HETFS: Zoxide Zsh initialization failed.'
    fi
  else
    print -u2 -- 'HETFS: Unable to generate Zoxide Zsh initialization.'
  fi

  unset _hetfs_zoxide_init
fi

# ---------------------------------------------------------------------------
# Helper commands
# ---------------------------------------------------------------------------

# Add a directory to the Zoxide database.
if (( ! $+commands[za] && ! $+functions[za] && ! $+aliases[za] )); then
  function za {
    emulate -L zsh

    if (( $# > 1 )); then
      print -u2 -- 'Usage: za [path]'
      return 2
    fi

    local path="${1:-$PWD}"
    command zoxide add -- "$path"
  }
fi

# Query matching directories.
if (( ! $+commands[zq] && ! $+functions[zq] && ! $+aliases[zq] )); then
  function zq {
    emulate -L zsh
    command zoxide query "$@"
  }
fi

# List matching directories.
if (( ! $+commands[zl] && ! $+functions[zl] && ! $+aliases[zl] )); then
  function zl {
    emulate -L zsh
    command zoxide query --list "$@"
  }
fi

# Remove a directory from the Zoxide database.
if (( ! $+commands[zr] && ! $+functions[zr] && ! $+aliases[zr] )); then
  function zr {
    emulate -L zsh

    if (( $# != 1 )); then
      print -u2 -- 'Usage: zr <path>'
      return 2
    fi

    command zoxide remove -- "$1"
  }
fi

# Clear the database after one confirmation.
if (( ! $+commands[zc] && ! $+functions[zc] && ! $+aliases[zc] )); then
  function zc {
    emulate -L zsh

    local output
    local directory
    local answer
    local count=0
    local failed=0
    local -a directories

    if ! output="$(command zoxide query --list)"; then
      print -u2 -- 'Unable to retrieve Zoxide database entries.'
      return 1
    fi

    if [[ -z "$output" ]]; then
      print -- 'The Zoxide database is already empty.'
      return 0
    fi

    directories=("${(@f)output}")

    for directory in "${directories[@]}"; do
      [[ -n "$directory" ]] && (( count += 1 ))
    done

    if (( count == 0 )); then
      print -- 'The Zoxide database is already empty.'
      return 0
    fi

    # Require a terminal for confirmation.
    if [[ ! -t 0 ]]; then
      print -u2 -- 'Cannot confirm database cleanup without a terminal.'
      return 1
    fi

    printf 'Remove all %d Zoxide database entries? [y/N] ' "$count" >&2

    if ! IFS= read -r answer; then
      return 1
    fi

    case "$answer" in
      [yY]|[yY][eE][sS])
        ;;
      *)
        print -- 'Zoxide database cleanup cancelled.'
        return 0
        ;;
    esac

    for directory in "${directories[@]}"; do
      [[ -n "$directory" ]] || continue

      if ! command zoxide remove -- "$directory"; then
        print -u2 -- "Failed to remove Zoxide entry: $directory"
        failed=1
      fi
    done

    if (( failed )); then
      print -u2 -- 'Zoxide database cleanup completed with errors.'
      return 1
    fi

    print -- 'Zoxide database cleared.'
  }
fi

# ---------------------------------------------------------------------------
# Completion marker
# ---------------------------------------------------------------------------

# Mark the module loaded only after successful native initialization
# or an intentional skip because z or zi already exists.
if (( _hetfs_zoxide_initialized )); then
  typeset -g _HETFS_ZSH_ZOXIDE_LOADED=1
fi

unset _hetfs_zoxide_initialized
