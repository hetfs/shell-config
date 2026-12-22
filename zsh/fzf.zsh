# HETFS Shell Config — fzf integration.
# SPDX-License-Identifier: MIT

[[ -n ${HETFS_ZSH_DISABLE_FZF-} ]] && return 0

if (( $+commands[fzf] )); then
  local _hetfs_fzf_init

  if _hetfs_fzf_init="$(fzf --zsh 2>/dev/null)" &&
     [[ -n "$_hetfs_fzf_init" ]]; then
    eval "$_hetfs_fzf_init"
  fi

  unset _hetfs_fzf_init
fi
