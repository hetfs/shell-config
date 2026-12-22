
# HETFS Shell Config — Zsh environment bootstrap.
# SPDX-License-Identifier: MIT
#
# Install as ~/.zshenv. Keep this file safe for non-interactive shells.

if [[ -n ${HOME-} ]]; then
  export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
  export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
  export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
  export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

  # Preserve an explicitly configured ZDOTDIR.
  if [[ -z ${ZDOTDIR-} ]]; then
    export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
  fi

  # Add personal executables only when the directory exists.
  # Do not create directories or duplicate PATH entries.
  if [[ -d "$HOME/.local/bin" ]]; then
    case ":${PATH-}:" in
      *":$HOME/.local/bin:"*) ;;
      *) export PATH="$HOME/.local/bin${PATH:+:$PATH}" ;;
    esac
  fi
fi
