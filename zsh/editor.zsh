# HETFS Shell Config — Zsh editor configuration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Editor resolution
# ---------------------------------------------------------------------------

# An anonymous function keeps implementation variables local and avoids
# adding a persistent helper function to the user's global namespace.

() {
  local editor=""
  local editor_candidate=""
  local editor_override="${HETFS_EDITOR_OVERRIDE-}"
  local editor_override_valid=0

  # Resolve an explicit override.
  #
  # A value containing a slash is treated as an executable path.
  # Otherwise, search PATH for an external executable.
  if [[ -n $editor_override ]]; then
    if [[ $editor_override == */* ]]; then
      if [[ -f $editor_override && -x $editor_override ]]; then
        editor=$editor_override
        editor_override_valid=1
      fi
    elif whence -p -- "$editor_override" >/dev/null 2>&1; then
      editor=$editor_override
      editor_override_valid=1
    fi
  fi

  # Preserve existing editor preferences unless a valid override exists.
  if (( ! editor_override_valid )); then
    if [[ -n ${VISUAL-} ]]; then
      editor=$VISUAL
    elif [[ -n ${EDITOR-} ]]; then
      editor=$EDITOR
    else
      for editor_candidate in \
        nvim \
        vim \
        vi \
        code \
        codium \
        nano \
        micro \
        notepad++ \
        notepad
      do
        if whence -p -- "$editor_candidate" >/dev/null 2>&1; then
          editor=$editor_candidate
          break
        fi
      done
    fi
  fi

  # -------------------------------------------------------------------------
  # Export editor preferences
  # -------------------------------------------------------------------------

  # An explicit valid override controls both editor variables.
  if (( editor_override_valid )); then
    EDITOR=$editor
    VISUAL=$editor
  elif [[ -n $editor ]]; then
    # Fill only missing preferences.
    : "${EDITOR:=$editor}"
    : "${VISUAL:=$EDITOR}"
  fi

  [[ -n ${EDITOR-} ]] && export EDITOR
  [[ -n ${VISUAL-} ]] && export VISUAL

  # -------------------------------------------------------------------------
  # Vim compatibility
  # -------------------------------------------------------------------------

  # Provide a Vim-compatible command when Neovim is selected.
  # Never replace an existing command, function, or alias.
  if [[ ${editor:t} == nvim ]] &&
     (( ! $+commands[vim] &&
        ! $+aliases[vim] &&
        ! $+functions[vim] )); then
    alias vim='nvim'
  fi
}
