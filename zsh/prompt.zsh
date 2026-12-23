# HETFS Shell Config — native Zsh prompt.
# SPDX-License-Identifier: MIT

# Allow users to disable the native prompt.
[[ -n ${HETFS_ZSH_DISABLE_PROMPT-} ]] && return 0

# Starship owns the prompt when its integration is active.
[[ ${HETFS_ZSH_PROMPT_ENGINE-} == starship ]] && return 0

# Preserve an explicitly user-managed prompt.
[[ -n ${HETFS_ZSH_PRESERVE_PROMPT-} ]] && return 0

# Configure a lightweight native prompt.
autoload -Uz colors
colors

if [[ -o interactive && ${TERM:-dumb} != dumb ]]; then
  PROMPT='%F{green}%n@%m%f:%F{blue}%~%f %F{magenta}%#%f '
else
  PROMPT='%n@%m:%~ %# '
fi

# Keep the right prompt available for user customization.
RPROMPT=''
