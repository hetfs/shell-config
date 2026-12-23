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
      __hetfs_bash_define_alias ls 'ls --color=auto'
      ;;
    darwin*|freebsd*|openbsd*|netbsd*)
      export CLICOLOR=1
      ;;
    *)
      ;;
  esac

  __hetfs_bash_define_alias ll 'ls -alF'
  __hetfs_bash_define_alias la 'ls -A'
  __hetfs_bash_define_alias l 'ls -CF'
fi

# --- Directory navigation ----------------------------------------------------

__hetfs_bash_define_alias .. 'cd ..'
__hetfs_bash_define_alias ... 'cd ../..'
