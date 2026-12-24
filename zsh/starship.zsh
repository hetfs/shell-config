# HETFS Shell Config — Starship integration.
# SPDX-License-Identifier: MIT

() {
  # -------------------------------------------------------------------------
  # Integration controls
  # -------------------------------------------------------------------------

  # Allow users to disable Starship integration.
  [[ -n ${HETFS_ZSH_DISABLE_STARSHIP-} ]] && return 0

  # Preserve an explicitly user-managed prompt.
  [[ -n ${HETFS_ZSH_PRESERVE_PROMPT-} ]] && return 0

  # -------------------------------------------------------------------------
  # Idempotency
  # -------------------------------------------------------------------------

  # Restore the prompt-engine indicator without reinitializing Starship.
  if (( ${+_HETFS_ZSH_STARSHIP_INITIALIZED} )); then
    typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
    return 0
  fi

  # Do not initialize Starship if another module or user configuration
  # has already declared it as the active prompt engine.
  if [[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]]; then
    typeset -g _HETFS_ZSH_STARSHIP_INITIALIZED=1
    return 0
  fi

  # -------------------------------------------------------------------------
  # Starship availability
  # -------------------------------------------------------------------------

  (( $+commands[starship] )) || return 0

  # -------------------------------------------------------------------------
  # Starship initialization
  # -------------------------------------------------------------------------

  local starship_init

  if starship_init="$(command starship init zsh 2>/dev/null)" &&
     [[ -n "$starship_init" ]] &&
     eval "$starship_init"; then

    typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
    typeset -g _HETFS_ZSH_STARSHIP_INITIALIZED=1
  fi
}
