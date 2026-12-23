# shellcheck shell=bash
# =============================================================================
# aliases.bash
#
# SPDX-License-Identifier: MIT
#
# General-purpose interactive Bash aliases.
#
# Application-specific aliases belong in dedicated modules.
# =============================================================================

# --- Directory listing -------------------------------------------------------

# Colorize ls only when the installed implementation supports it.
if command ls --color=auto -d . >/dev/null 2>&1; then
  alias ls='ls --color=auto'
else
  export CLICOLOR=1
fi

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# --- Directory navigation ----------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
