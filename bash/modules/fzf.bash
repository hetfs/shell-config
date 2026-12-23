# shellcheck shell=bash
# =============================================================================
# fzf.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize fzf integration for interactive Bash.
#
# Responsibilities:
#   - Check whether fzf is available.
#   - Load Bash-specific key bindings and completion.
#   - Prevent repeated initialization.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_FZF-} ]] && return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_BASH_FZF_INITIALIZED-} ]] && return 0

# --- fzf availability --------------------------------------------------------

command -v fzf >/dev/null 2>&1 || return 0

# --- Bash integration --------------------------------------------------------

if __hetfs_fzf_init="$(command fzf --bash 2>/dev/null)" &&
   [[ -n $__hetfs_fzf_init ]] &&
   eval "$__hetfs_fzf_init"; then
  __HETFS_BASH_FZF_INITIALIZED=1
fi

# --- Cleanup -----------------------------------------------------------------

unset __hetfs_fzf_init
