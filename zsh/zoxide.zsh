# HETFS Shell Config — Zoxide integration.
# SPDX-License-Identifier: MIT

() {
  # -------------------------------------------------------------------------
  # Integration controls
  # -------------------------------------------------------------------------

  [[ -n ${HETFS_ZSH_DISABLE_ZOXIDE-} ]] && return 0

  # Require an executable, not an alias or function.
  (( $+commands[zoxide] )) || return 0

  # Avoid repeated initialization.
  (( ${+_HETFS_ZSH_ZOXIDE_LOADED} )) && return 0

  # -------------------------------------------------------------------------
  # Configuration precedence
  # -------------------------------------------------------------------------

  local precedence="${HETFS_CONFIG_PRECEDENCE:-user}"

  case "$precedence" in
    user|hetfs)
      ;;
    *)
      print -u2 -- \
        "HETFS Zsh: invalid HETFS_CONFIG_PRECEDENCE '${precedence}'; using 'user'."
      precedence=user
      ;;
  esac

  # -------------------------------------------------------------------------
  # Ownership helper
  # -------------------------------------------------------------------------

  # Preserve existing aliases and functions in user mode.
  # Replace conflicting aliases and functions in hetfs mode.
  # External executables do not participate in ownership decisions.

  _hetfs_zoxide_can_define() {
    local name="$1"

    if [[ "$precedence" == hetfs ]]; then
      if (( $+aliases[$name] )); then
        unalias "$name" || return 1
      fi

      if (( $+functions[$name] )); then
        unfunction "$name" || return 1
      fi

      return 0
    fi

    (( ! $+aliases[$name] && ! $+functions[$name] ))
  }

  # -------------------------------------------------------------------------
  # Native Zsh integration
  # -------------------------------------------------------------------------

  local native_status=0
  local zoxide_init

  # In user mode, preserve both commands if either one is already defined.
  if [[ "$precedence" == user ]] &&
     (( $+aliases[z] || $+functions[z] ||
        $+aliases[zi] || $+functions[zi] )); then
    native_status=2
  else
    # Generate and validate initialization before replacing user definitions.
    if ! zoxide_init="$(command zoxide init zsh 2>/dev/null)" ||
       [[ -z "$zoxide_init" ]]; then
      print -u2 -- \
        'HETFS Zsh: unable to generate Zoxide initialization.'
      native_status=1
    elif ! print -r -- "$zoxide_init" | command zsh -n; then
      print -u2 -- \
        'HETFS Zsh: generated Zoxide initialization is invalid.'
      native_status=1
    else
      # Replace existing public commands only after validation succeeds.
      if [[ "$precedence" == hetfs ]]; then
        if (( $+aliases[z] )); then
          unalias z || return 1
        fi

        if (( $+functions[z] )); then
          unfunction z || return 1
        fi

        if (( $+aliases[zi] )); then
          unalias zi || return 1
        fi

        if (( $+functions[zi] )); then
          unfunction zi || return 1
        fi
      fi

      if ! eval "$zoxide_init"; then
        print -u2 -- \
          'HETFS Zsh: Zoxide initialization failed.'
        native_status=1
      fi
    fi
  fi

  # -------------------------------------------------------------------------
  # Helper commands
  # -------------------------------------------------------------------------

  # Add a directory to the Zoxide database.
  if _hetfs_zoxide_can_define za; then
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
  if _hetfs_zoxide_can_define zq; then
    function zq {
      emulate -L zsh
      command zoxide query "$@"
    }
  fi

  # List matching directories.
  if _hetfs_zoxide_can_define zl; then
    function zl {
      emulate -L zsh
      command zoxide query --list "$@"
    }
  fi

  # Remove a directory from the Zoxide database.
  if _hetfs_zoxide_can_define zr; then
    function zr {
      emulate -L zsh

      if (( $# != 1 )); then
        print -u2 -- 'Usage: zr <path>'
        return 2
      fi

      command zoxide remove -- "$1"
    }
  fi

  # Clear the Zoxide database after explicit terminal confirmation.
  if _hetfs_zoxide_can_define zc; then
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

      # Require an available terminal for destructive confirmation.
      if [[ ! -r /dev/tty ]]; then
        print -u2 -- 'Cannot confirm database cleanup without a terminal.'
        return 1
      fi

      printf 'Remove all %d Zoxide database entries? [y/N] ' "$count" >&2

      if ! IFS= read -r answer </dev/tty; then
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

  # -------------------------------------------------------------------------
  # Completion marker and cleanup
  # -------------------------------------------------------------------------

  # Native initialization is resolved when:
  #   0 = initialization succeeded.
  #   2 = existing user definitions were intentionally preserved.
  #
  # A generation, syntax-validation, or evaluation failure remains retryable.
  if (( native_status == 0 || native_status == 2 )); then
    typeset -g _HETFS_ZSH_ZOXIDE_LOADED=1
  fi

  unfunction _hetfs_zoxide_can_define
}
