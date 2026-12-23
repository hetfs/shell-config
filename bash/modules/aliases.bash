# shellcheck shell=bash
# =============================================================================
# aliases.bash
#
# SPDX-License-Identifier: MIT
#
# General-purpose interactive Bash aliases.
#
# Responsibilities:
#   - Provide portable directory-listing aliases.
#   - Configure color support where available.
#   - Provide convenient directory-navigation aliases.
#
# Application-specific aliases belong in dedicated modules.
# =============================================================================

# --- Directory listing -------------------------------------------------------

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

# --- Directory navigation ----------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
