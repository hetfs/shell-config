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
#   - Defer to Starship when successfully initialized.
#   - Preserve explicitly user-owned prompts.
#   - Allow users to disable native prompt configuration.
#
# No external commands, installation, network access, or filesystem changes.
# =============================================================================

# ---------------------------------------------------------------------------
# Disable switch
# ---------------------------------------------------------------------------

[[ -n ${HETFS_BASH_DISABLE_PROMPT-} ]] && return 0

# ---------------------------------------------------------------------------
# Prompt ownership
# ---------------------------------------------------------------------------

# Starship owns the prompt when its integration is active.
[[ ${HETFS_BASH_PROMPT_ENGINE-} == starship ]] && return 0

# Preserve an explicitly user-managed prompt.
[[ -n ${HETFS_BASH_PRESERVE_PROMPT-} ]] && return 0

# ---------------------------------------------------------------------------
# Terminal colors
# ---------------------------------------------------------------------------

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

# ---------------------------------------------------------------------------
# Native prompt
# ---------------------------------------------------------------------------

PS1="${__hetfs_prompt_user}\u@\h${__hetfs_prompt_reset}:${__hetfs_prompt_path}\w${__hetfs_prompt_reset} ${__hetfs_prompt_symbol}\\$ ${__hetfs_prompt_reset}"

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

unset __hetfs_prompt_reset
unset __hetfs_prompt_user
unset __hetfs_prompt_path
unset __hetfs_prompt_symbol
