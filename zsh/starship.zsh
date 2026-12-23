# HETFS Shell Config — Starship integration.
# SPDX-License-Identifier: MIT

# Allow users to disable Starship integration.
[[ -n ${HETFS_ZSH_DISABLE_STARSHIP-} ]] && return 0

# Do not initialize Starship when it is unavailable.
(( $+commands[starship] )) || return 0

# Generate the native Zsh initialization script.
typeset _hetfs_starship_init

if _hetfs_starship_init="$(command starship init zsh 2>/dev/null)" &&
   [[ -n "$_hetfs_starship_init" ]]; then

  # Mark Starship as the active prompt engine only after
  # its initialization script executes successfully.
  if eval "$_hetfs_starship_init"; then
    typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
  fi
fi

unset _hetfs_starship_init
