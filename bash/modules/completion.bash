# shellcheck shell=bash
# =============================================================================
# completion.bash
#
# SPDX-License-Identifier: MIT
#
# Bash programmable completion initialization.
#
# Loads an existing system or Homebrew Bash completion script when available.
# Does not install packages, create files, or modify completion configuration.
# =============================================================================

# --- Completion initialization -----------------------------------------------

if ! shopt -oq posix && [[ -z ${BASH_COMPLETION_VERSINFO+x} ]]; then
  for __bashrc_completion in \
    "${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh}" \
    /usr/share/bash-completion/bash_completion \
    /etc/bash_completion
  do
    [[ -n $__bashrc_completion && -r $__bashrc_completion ]] || continue

    # shellcheck disable=SC1090
    . "$__bashrc_completion"
    break
  done
fi

# --- Cleanup -----------------------------------------------------------------

unset __bashrc_completion
