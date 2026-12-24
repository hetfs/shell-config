# HETFS Shell Config — native Zsh prompt.
# SPDX-License-Identifier: MIT

() {
  # -------------------------------------------------------------------------
  # Integration controls
  # -------------------------------------------------------------------------

  [[ -n ${HETFS_ZSH_DISABLE_PROMPT-} ]] && return 0

  # Preserve an explicitly user-managed prompt.
  [[ -n ${HETFS_ZSH_PRESERVE_PROMPT-} ]] && return 0

  # Starship owns the prompt when its integration is active.
  [[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]] && return 0

  # -------------------------------------------------------------------------
  # Idempotency
  # -------------------------------------------------------------------------

  if (( ${+_HETFS_ZSH_PROMPT_INITIALIZED} )); then
    typeset -g HETFS_ZSH_PROMPT_ENGINE=native
    return 0
  fi

  # -------------------------------------------------------------------------
  # Native prompt
  # -------------------------------------------------------------------------

  if [[ -n ${TERM-} &&
        ${TERM} != dumb &&
        -t 1 ]]; then
    typeset -g PROMPT='%F{green}%n@%m%f:%F{blue}%~%f %F{magenta}%#%f '
  else
    typeset -g PROMPT='%n@%m:%~ %# '
  fi

  # -------------------------------------------------------------------------
  # Initialization state
  # -------------------------------------------------------------------------

  # Record ownership only after successfully configuring the prompt.
  typeset -g HETFS_ZSH_PROMPT_ENGINE=native
  typeset -g _HETFS_ZSH_PROMPT_INITIALIZED=1
}
