# shellcheck shell=bash
# =============================================================================
# prompt.bash
#
# SPDX-License-Identifier: MIT
#
# Configure the native Bash prompt.
#
# Responsibilities:
#   - Provide a lightweight native Bash prompt.
#   - Defer to Starship when its integration is active.
#   - Preserve an existing user-defined PS1.
#   - Allow users to disable the native prompt explicitly.
#
# No external commands, installation, network access, or filesystem changes.
# =============================================================================

# --- Disable switch ----------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_PROMPT-} ]] && return 0

# --- Prompt ownership --------------------------------------------------------

# Starship owns the prompt when its integration initialized successfully.
[[ ${HETFS_BASH_PROMPT_ENGINE-} == starship ]] && return 0

# Respect an existing prompt configured by the user or another integration.
[[ -n ${PS1-} ]] && return 0

# --- Terminal colors ---------------------------------------------------------

if [[ -n ${TERM-} &&
      ${TERM} != dumb &&
      -t 1 ]]; then
  __hetfs_prompt_reset='\[\e[0m\]'
  __hetfs_prompt_user='\[\e[1;32m\]'
  __hetfs_prompt_path='\[\e[1;34m\]'
  __hetfs_prompt_symbol='\[\e[1;35m\]'
else
  __hetfs_prompt_reset=''
  __hetfs_prompt_user=''
  __hetfs_prompt_path=''
  __hetfs_prompt_symbol=''
fi

# --- Native prompt -----------------------------------------------------------

# Format:
#   user@host:~/current-directory $
#
# Bash prompt escapes are evaluated by Bash when displaying PS1.
PS1="${__hetfs_prompt_user}\u@\h${__hetfs_prompt_reset}:${__hetfs_prompt_path}\w${__hetfs_prompt_reset} ${__hetfs_prompt_symbol}\\$ ${__hetfs_prompt_reset}"

# --- Cleanup -----------------------------------------------------------------

unset __hetfs_prompt_reset
unset __hetfs_prompt_user
unset __hetfs_prompt_path
unset __hetfs_prompt_symbol
