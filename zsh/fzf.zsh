# HETFS Shell Config — fzf integration.
# SPDX-License-Identifier: MIT

# Allow users to disable fzf integration.
[[ -n ${HETFS_ZSH_DISABLE_FZF-} ]] && return 0

# Do not initialize fzf when it is unavailable.
(( $+commands[fzf] )) || return 0

# Generate the native Zsh integration script.
typeset _hetfs_fzf_init

if _hetfs_fzf_init="$(command fzf --zsh 2>/dev/null)" &&
   [[ -n "$_hetfs_fzf_init" ]]; then
  eval "$_hetfs_fzf_init"
fi

unset _hetfs_fzf_init
