# HETFS Shell Config — zoxide integration.
# SPDX-License-Identifier: MIT

[[ -n ${HETFS_ZSH_DISABLE_ZOXIDE-} ]] && return 0

if (( $+commands[zoxide] )); then
  local _hetfs_zoxide_init

  if _hetfs_zoxide_init="$(zoxide init zsh 2>/dev/null)" &&
     [[ -n "$_hetfs_zoxide_init" ]]; then
    eval "$_hetfs_zoxide_init"
  fi

  unset _hetfs_zoxide_init
fi
