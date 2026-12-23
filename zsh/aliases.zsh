# HETFS Shell Config — general-purpose interactive Zsh aliases.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Directory listing
# ---------------------------------------------------------------------------

# Eza owns directory-listing commands when enabled and available.
# Provide portable fallbacks only when Eza is disabled or unavailable.
if [[ -n ${HETFS_ZSH_DISABLE_EZA-} ]] || (( ! $+commands[eza] )); then
  # Preserve existing user-defined aliases and functions.
  if (( ! $+aliases[ls] && ! $+functions[ls] )); then
    case ${OSTYPE-} in
      linux*|msys*|cygwin*|win32*)
        alias ls='ls --color=auto'
        ;;
      darwin*|freebsd*|openbsd*|netbsd*)
        export CLICOLOR=1
        ;;
    esac
  fi

  if (( ! $+commands[ll] && ! $+functions[ll] && ! $+aliases[ll] )); then
    alias ll='ls -alF'
  fi

  if (( ! $+commands[la] && ! $+functions[la] && ! $+aliases[la] )); then
    alias la='ls -A'
  fi

  if (( ! $+commands[l] && ! $+functions[l] && ! $+aliases[l] )); then
    alias l='ls -CF'
  fi
fi

# ---------------------------------------------------------------------------
# Directory navigation
# ---------------------------------------------------------------------------

if (( ! $+commands[..] && ! $+functions[..] && ! $+aliases[..] )); then
  alias ..='cd ..'
fi

if (( ! $+commands[...] && ! $+functions[...] && ! $+aliases[...] )); then
  alias ...='cd ../..'
fi
