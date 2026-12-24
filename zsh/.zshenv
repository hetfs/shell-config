# HETFS Shell Config — Zsh environment bootstrap.
# SPDX-License-Identifier: MIT
#
# Install as ~/.zshenv. Keep this file safe for non-interactive shells.

if [[ -n ${HOME-} ]]; then
  # XDG Base Directory defaults.
  # Relative paths are invalid and fall back to their defaults.
  case ${XDG_CONFIG_HOME-} in
    /*) ;;
    *) export XDG_CONFIG_HOME="$HOME/.config" ;;
  esac

  case ${XDG_CACHE_HOME-} in
    /*) ;;
    *) export XDG_CACHE_HOME="$HOME/.cache" ;;
  esac

  case ${XDG_DATA_HOME-} in
    /*) ;;
    *) export XDG_DATA_HOME="$HOME/.local/share" ;;
  esac

  case ${XDG_STATE_HOME-} in
    /*) ;;
    *) export XDG_STATE_HOME="$HOME/.local/state" ;;
  esac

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
