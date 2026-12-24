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
  # Prompt ownership
  # -------------------------------------------------------------------------

  # Do not replace an existing HETFS native prompt.
  [[ ${HETFS_ZSH_PROMPT_ENGINE-} == native ]] && return 0

  # -------------------------------------------------------------------------
  # Idempotency
  # -------------------------------------------------------------------------

  if (( ${+_HETFS_ZSH_STARSHIP_INITIALIZED} )); then
    typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
    return 0
  fi

  # Respect an existing Starship ownership declaration.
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

  if ! starship_init="$(command starship init zsh 2>/dev/null)" ||
     [[ -z "$starship_init" ]]; then
    print -u2 -- \
      "HETFS Zsh: Starship initialization code could not be generated."
    return 0
  fi

  if ! eval "$starship_init"; then
    print -u2 -- \
      "HETFS Zsh: Starship initialization failed; using the fallback prompt."
    return 0
  fi

  # -------------------------------------------------------------------------
  # Initialization state
  # -------------------------------------------------------------------------

  # Mark ownership only after successful initialization.
  typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
  typeset -g _HETFS_ZSH_STARSHIP_INITIALIZED=1
}
