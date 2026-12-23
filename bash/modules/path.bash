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
  local entry
  local -a path_entries=()

  [[ -n $dir && -d $dir ]] || return 0

  # Compare PATH entries as literal strings, not shell patterns.
  local IFS=:
  read -r -a path_entries <<< "${PATH-}"

  for entry in "${path_entries[@]}"; do
    [[ $entry == "$dir" ]] && return 0
  done

  PATH="${dir}${PATH:+:$PATH}"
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
