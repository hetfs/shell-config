# HETFS Shell Config — Zsh editor configuration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Editor resolution
# ---------------------------------------------------------------------------

_hetfs_editor=""

# An explicit HETFS override takes precedence when executable.
if [[ -n ${HETFS_EDITOR_OVERRIDE-} ]] &&
   (( $+commands[$HETFS_EDITOR_OVERRIDE] )); then
  _hetfs_editor=$HETFS_EDITOR_OVERRIDE
else
  # Preserve existing editor preferences.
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
      if (( $+commands[$_hetfs_editor_candidate] )); then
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
if [[ -n ${HETFS_EDITOR_OVERRIDE-} ]] &&
   (( $+commands[$HETFS_EDITOR_OVERRIDE] )); then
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
unset _hetfs_editor_candidate
