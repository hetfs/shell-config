# HETFS Shell Config — native Zsh prompt.
# SPDX-License-Identifier: MIT

# Allow users to disable the native prompt.
[[ -n ${HETFS_ZSH_DISABLE_PROMPT-} ]] && return 0

# Starship owns the prompt when successfully initialized.
[[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]] && return 0

# Preserve an explicitly user-managed prompt.
#
# Set HETFS_ZSH_PRESERVE_PROMPT=1 before loading this module
# when another configuration owns PROMPT.
[[ -n ${HETFS_ZSH_PRESERVE_PROMPT-} ]] && return 0

# ---------------------------------------------------------------------------
# Native prompt
# ---------------------------------------------------------------------------

if [[ ${TERM:-dumb} != dumb ]]; then
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f %F{magenta}%#%f '
else
  PROMPT='%n@%m:%~ %# '
fi
