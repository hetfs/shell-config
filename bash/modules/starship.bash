
# shellcheck shell=bash
# =============================================================================
# starship.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize Starship prompt integration for interactive Bash.
#
# Responsibilities:
#   - Preserve explicitly user-managed prompts.
#   - Check whether Starship is available.
#   - Initialize Starship's native Bash integration once.
#   - Expose the active prompt engine to other HETFS modules.
#   - Allow users to disable the integration explicitly.
#
# No installation, network access, or filesystem modifications.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_STARSHIP-} ]] && return 0

# --- Prompt ownership --------------------------------------------------------

# Do not take ownership of an explicitly user-managed prompt.
[[ -n ${HETFS_BASH_PRESERVE_PROMPT-} ]] && return 0

# --- Idempotency -------------------------------------------------------------

# Restore the prompt-engine indicator without reinitializing Starship.
if [[ -n ${__HETFS_BASH_STARSHIP_INITIALIZED-} ]]; then
  HETFS_BASH_PROMPT_ENGINE=starship
  return 0
fi

# Do not initialize Starship if another integration already owns the prompt.
[[ ${HETFS_BASH_PROMPT_ENGINE-} == starship ]] && return 0

# --- Starship availability ---------------------------------------------------

command -v starship >/dev/null 2>&1 || return 0

# --- Bash integration --------------------------------------------------------

__hetfs_bash_initialize_starship() {
  local starship_init

  if starship_init="$(command starship init bash 2>/dev/null)" &&
     [[ -n $starship_init ]] &&
     eval "$starship_init"; then
    HETFS_BASH_PROMPT_ENGINE=starship
    __HETFS_BASH_STARSHIP_INITIALIZED=1
    return 0
  fi

  return 1
}

__hetfs_bash_initialize_starship
__hetfs_bash_starship_status=$?

unset -f __hetfs_bash_initialize_starship
unset __hetfs_bash_starship_status

return 0
