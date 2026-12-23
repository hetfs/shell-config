# HETFS Shell Config — Starship integration.
# SPDX-License-Identifier: MIT

[[ -n ${HETFS_ZSH_DISABLE_STARSHIP-} ]] && return 0

if (( $+commands[starship] )); then
  local _hetfs_starship_init

  if _hetfs_starship_init="$(starship init zsh 2>/dev/null)" &&
     [[ -n "$_hetfs_starship_init" ]]; then
    eval "$_hetfs_starship_init"
  fi

  unset _hetfs_starship_init
fi
