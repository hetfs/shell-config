
# shellcheck shell=bash
# =============================================================================
# aliases.bash
#
# SPDX-License-Identifier: MIT
#
# General-purpose interactive Bash aliases.
#
# Responsibilities:
#   - Provide portable directory-listing aliases when Eza is unavailable.
#   - Configure color support where available.
#   - Provide convenient directory-navigation aliases.
#
# Application-specific aliases belong in dedicated modules.
# =============================================================================

# --- Directory listing -------------------------------------------------------

if [[ -n ${HETFS_BASH_DISABLE_EZA-} ]] ||
   ! type -P eza >/dev/null 2>&1; then
  case ${OSTYPE-} in
    linux*|msys*|cygwin*|win32*)
      alias ls='ls --color=auto'
      ;;
    darwin*|freebsd*|openbsd*|netbsd*)
      export CLICOLOR=1
      ;;
    *)
      ;;
  esac

  alias ll='ls -alF'
  alias la='ls -A'
  alias l='ls -CF'
fi

# --- Directory navigation ----------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
