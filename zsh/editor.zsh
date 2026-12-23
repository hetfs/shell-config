# HETFS Shell Config — Zsh editor configuration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Editor resolution
# ---------------------------------------------------------------------------

_hetfs_editor=""
_hetfs_editor_override_valid=0

# Resolve an explicit override by command name or executable path.
if [[ -n ${HETFS_EDITOR_OVERRIDE-} ]] &&
   command -v -- "$HETFS_EDITOR_OVERRIDE" >/dev/null 2>&1; then
  _hetfs_editor=$HETFS_EDITOR_OVERRIDE
  _hetfs_editor_override_valid=1
fi

# Preserve existing editor preferences unless an explicit override is valid.
if (( ! _hetfs_editor_override_valid )); then
  if [[ -n ${VISUAL-} ]]; then
    _hetfs_editor=$VISUAL
  elif [[ -n ${EDITOR-} ]]; then
    _hetfs_editor=$EDITOR
  else
    for _hetfs_editor_candidate in \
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
      if command -v -- "$_hetfs_editor_candidate" >/dev/null 2>&1; then
        _hetfs_editor=$_hetfs_editor_candidate
        break
      fi
    done
  fi
fi

# ---------------------------------------------------------------------------
# Export editor preferences
# ---------------------------------------------------------------------------

# An explicit override controls both editor variables.
if (( _hetfs_editor_override_valid )); then
  EDITOR=$_hetfs_editor
  VISUAL=$_hetfs_editor
elif [[ -n $_hetfs_editor ]]; then
  # Fill only missing preferences.
  : "${EDITOR:=$_hetfs_editor}"
  : "${VISUAL:=$EDITOR}"
fi

[[ -n ${EDITOR-} ]] && export EDITOR
[[ -n ${VISUAL-} ]] && export VISUAL

# ---------------------------------------------------------------------------
# Vim compatibility
# ---------------------------------------------------------------------------

# Provide a Vim-compatible command when Neovim is selected.
# Never replace an existing command, function, or alias.
if [[ ${_hetfs_editor:t} == nvim ]] &&
   (( ! $+commands[vim] &&
      ! $+aliases[vim] &&
      ! $+functions[vim] )); then
  alias vim='nvim'
fi

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

unset _hetfs_editor
unset _hetfs_editor_override_valid
unset _hetfs_editor_candidate
