# shellcheck shell=bash
# =============================================================================
# environment.bash
#
# SPDX-License-Identifier: MIT
#
# Initialize standard environment variables for HETFS Shell Config.
#
# Responsibilities:
#   - Establish XDG Base Directory defaults.
#   - Reject relative XDG paths.
#   - Preserve explicitly configured absolute paths.
#   - Export the resulting environment variables.
#
# No directory creation, filesystem modification, or external commands.
# =============================================================================

# Environment defaults require a valid home directory.
if [[ -n ${HOME-} ]]; then
  # XDG Base Directory values must be absolute paths.
  case ${XDG_CONFIG_HOME-} in
    /*) ;;
    *) XDG_CONFIG_HOME="$HOME/.config" ;;
  esac

  case ${XDG_DATA_HOME-} in
    /*) ;;
    *) XDG_DATA_HOME="$HOME/.local/share" ;;
  esac

  case ${XDG_STATE_HOME-} in
    /*) ;;
    *) XDG_STATE_HOME="$HOME/.local/state" ;;
  esac

  case ${XDG_CACHE_HOME-} in
    /*) ;;
    *) XDG_CACHE_HOME="$HOME/.cache" ;;
  esac
fi

# Export only variables that have been defined.
[[ -n ${XDG_CONFIG_HOME+x} ]] && export XDG_CONFIG_HOME
[[ -n ${XDG_DATA_HOME+x} ]] && export XDG_DATA_HOME
[[ -n ${XDG_STATE_HOME+x} ]] && export XDG_STATE_HOME
[[ -n ${XDG_CACHE_HOME+x} ]] && export XDG_CACHE_HOME
