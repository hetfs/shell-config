# shellcheck shell=bash
# =============================================================================
# completion.bash
#
# SPDX-License-Identifier: MIT
#
# Bash programmable completion initialization.
#
# Responsibilities:
#   - Load an existing system or Homebrew completion script.
#   - Avoid repeated initialization.
#   - Respect POSIX mode.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- POSIX compatibility -----------------------------------------------------

shopt -oq posix && return 0

# --- Existing completion framework ------------------------------------------

[[ -n ${BASH_COMPLETION_VERSINFO+x} ]] && return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_BASH_COMPLETION_INITIALIZED-} ]] && return 0

# --- Completion discovery ----------------------------------------------------

for __bashrc_completion in \
  "${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh}" \
  /opt/homebrew/etc/profile.d/bash_completion.sh \
  /usr/local/etc/profile.d/bash_completion.sh \
  /usr/share/bash-completion/bash_completion \
  /etc/bash_completion
do
  [[ -n $__bashrc_completion && -r $__bashrc_completion ]] || continue

  # shellcheck disable=SC1090
  if . "$__bashrc_completion"; then
    __HETFS_BASH_COMPLETION_INITIALIZED=1
    break
  fi
done

# --- Cleanup -----------------------------------------------------------------

unset __bashrc_completion
