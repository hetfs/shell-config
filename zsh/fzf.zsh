# HETFS Shell Config — fzf integration.
# SPDX-License-Identifier: MIT

() {
  # -------------------------------------------------------------------------
  # Integration controls
  # -------------------------------------------------------------------------

  [[ -n ${HETFS_ZSH_DISABLE_FZF-} ]] && return 0

  # -------------------------------------------------------------------------
  # Idempotency
  # -------------------------------------------------------------------------

  (( ${+_HETFS_ZSH_FZF_INITIALIZED} )) && return 0

  # -------------------------------------------------------------------------
  # fzf availability
  # -------------------------------------------------------------------------

  # Require an executable, not an alias or function.
  (( $+commands[fzf] )) || return 0

  # -------------------------------------------------------------------------
  # Native Zsh integration
  # -------------------------------------------------------------------------

  local fzf_init

  if ! fzf_init="$(command fzf --zsh 2>/dev/null)" ||
     [[ -z "$fzf_init" ]]; then
    return 0
  fi

  if ! eval "$fzf_init"; then
    return 0
  fi

  # -------------------------------------------------------------------------
  # Completion marker
  # -------------------------------------------------------------------------

  # Mark initialization only after successful evaluation.
  typeset -g _HETFS_ZSH_FZF_INITIALIZED=1
}
