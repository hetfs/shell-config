# HETFS Shell Config — native Zsh prompt.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Disable switch
# ---------------------------------------------------------------------------

[[ -n ${HETFS_ZSH_DISABLE_PROMPT-} ]] && return 0

# ---------------------------------------------------------------------------
# Prompt ownership
# ---------------------------------------------------------------------------

# Preserve an explicitly user-managed prompt.
#
# Set HETFS_ZSH_PRESERVE_PROMPT=1 before loading this module
# when another configuration owns PROMPT.
[[ -n ${HETFS_ZSH_PRESERVE_PROMPT-} ]] && return 0

# Starship owns the prompt when its integration is active.
[[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]] && return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

(( ${+_HETFS_ZSH_PROMPT_INITIALIZED} )) && return 0

# ---------------------------------------------------------------------------
# Native prompt
# ---------------------------------------------------------------------------

if [[ -n ${TERM-} &&
      ${TERM} != dumb &&
      -t 1 ]]; then
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f %F{magenta}%#%f '
else
  PROMPT='%n@%m:%~ %# '
fi

# Mark initialization only after the prompt has been configured.
typeset -g _HETFS_ZSH_PROMPT_INITIALIZED=1

return 0
