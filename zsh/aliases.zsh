# HETFS Shell Config — general-purpose interactive Zsh aliases.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Configuration precedence
# ---------------------------------------------------------------------------
#
# user (default):
#   Preserve existing user aliases and functions.
#
# hetfs:
#   HETFS definitions take precedence over conflicting aliases and functions.
#
# Invalid values:
#   Warn and fall back to user precedence.
#
# External executables do not participate in alias ownership decisions.

() {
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
  # Alias ownership helper
  # -------------------------------------------------------------------------
  #
  # Define an alias when:
  #   - HETFS precedence is selected, or
  #   - Neither a user alias nor a user function already owns the name.
  #
  # External commands are intentionally ignored.

  local name
  local definition

  _hetfs_define_alias() {
    name="$1"
    definition="$2"

    if [[ "$precedence" == hetfs ]] ||
       (( ! $+aliases[$name] && ! $+functions[$name] )); then
      alias "${name}=${definition}"
    fi
  }

  # -------------------------------------------------------------------------
  # Directory listing
  # -------------------------------------------------------------------------
  #
  # Eza owns listing aliases when enabled and available.
  # Provide portable fallbacks otherwise.

  if [[ -n ${HETFS_ZSH_DISABLE_EZA-} ]] ||
     (( ! $+commands[eza] )); then

    # Preserve the platform-specific behavior of the native ls command.
    case ${OSTYPE-} in
      linux*|msys*|cygwin*|win32*)
        _hetfs_define_alias ls "'ls --color=auto'"
        ;;
      darwin*|freebsd*|openbsd*|netbsd*)
        export CLICOLOR=1
        ;;
    esac

    _hetfs_define_alias ll "'ls -alF'"
    _hetfs_define_alias la "'ls -A'"
    _hetfs_define_alias l "'ls -CF'"
  fi

  # -------------------------------------------------------------------------
  # Directory navigation
  # -------------------------------------------------------------------------

  _hetfs_define_alias .. "'cd ..'"
  _hetfs_define_alias ... "'cd ../..'"

  unfunction _hetfs_define_alias
}
