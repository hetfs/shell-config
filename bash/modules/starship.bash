# shellcheck shell=bash
# =============================================================================
# starship.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize Starship prompt integration for interactive Bash.
#
# Responsibilities:
#   - Check whether Starship is available.
#   - Initialize Starship's native Bash integration.
#   - Expose the active prompt engine to other HETFS modules.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_STARSHIP-} ]] && return 0

# --- Starship availability ---------------------------------------------------

command -v starship >/dev/null 2>&1 || return 0

# --- Bash integration --------------------------------------------------------

if __hetfs_starship_init="$(command starship init bash 2>/dev/null)" &&
   [[ -n $__hetfs_starship_init ]]; then

  if eval "$__hetfs_starship_init"; then
    HETFS_BASH_PROMPT_ENGINE=starship
  fi
fi

# --- Cleanup -----------------------------------------------------------------

unset __hetfs_starship_init
