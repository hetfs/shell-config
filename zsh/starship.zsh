# HETFS Shell Config — Starship integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Integration controls
# ---------------------------------------------------------------------------

# Allow users to disable Starship integration.
[[ -n ${HETFS_ZSH_DISABLE_STARSHIP-} ]] && return 0

# Do not initialize Starship when it is unavailable.
(( $+commands[starship] )) || return 0

# Avoid registering Starship hooks more than once.
[[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]] && return 0

# ---------------------------------------------------------------------------
# Starship initialization
# ---------------------------------------------------------------------------

typeset _hetfs_starship_init

if _hetfs_starship_init="$(command starship init zsh 2>/dev/null)" &&
   [[ -n "$_hetfs_starship_init" ]]; then

  if eval "$_hetfs_starship_init"; then
    typeset -g HETFS_ZSH_PROMPT_ENGINE=starship
  fi
fi

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

unset _hetfs_starship_init
