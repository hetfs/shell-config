# shellcheck shell=bash
# =============================================================================
# path.bash
#
# SPDX-License-Identifier: MIT
#
# PATH configuration for interactive Bash.
#
# Responsibilities:
#   - Detect an existing Homebrew installation.
#   - Add Homebrew and user binary directories to PATH.
#   - Avoid duplicate PATH entries.
#
# No installation, directory creation, or network access.
# =============================================================================

# --- PATH helper -------------------------------------------------------------

__bashrc_prepend_path() {
  local dir="$1"

  [[ -n $dir && -d $dir ]] || return 0

  case ":${PATH-}:" in
    *":$dir:"*) ;;
    *) PATH="${dir}${PATH:+:$PATH}" ;;
  esac
}

# --- Homebrew ----------------------------------------------------------------

# Detect without assuming a single installation prefix.
for __bashrc_prefix in \
  "${HOMEBREW_PREFIX-}" \
  /opt/homebrew \
  /usr/local \
  /home/linuxbrew/.linuxbrew
do
  [[ -n $__bashrc_prefix ]] || continue
  [[ -x $__bashrc_prefix/bin/brew ]] || continue

  export HOMEBREW_PREFIX="$__bashrc_prefix"

  __bashrc_prepend_path "$HOMEBREW_PREFIX/sbin"
  __bashrc_prepend_path "$HOMEBREW_PREFIX/bin"
  break
done

# --- User binaries -----------------------------------------------------------

# Final order:
# ~/.local/bin → ~/bin → Homebrew bin → Homebrew sbin → inherited PATH.

if [[ -n ${HOME-} ]]; then
  __bashrc_prepend_path "$HOME/bin"
  __bashrc_prepend_path "$HOME/.local/bin"
fi

export PATH

# --- Cleanup -----------------------------------------------------------------

unset __bashrc_prefix

# Keep __bashrc_prepend_path available for local.bash.
