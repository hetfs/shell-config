# shellcheck shell=bash
# =============================================================================
# editor.bash
#
# SPDX-License-Identifier: MIT
#
# Resolve the preferred external editor.
#
# Priority:
#   1. HETFS_EDITOR_OVERRIDE
#   2. Existing VISUAL or EDITOR
#   3. nvim, vim, vi, code, codium, nano, micro,
#      notepad++, notepad
#
# Preserve existing user-defined commands and aliases.
# No installation or filesystem modification.
# =============================================================================

__hetfs_editor=""
__hetfs_editor_override_valid=0

# Resolve an explicit override by command name or executable path.
if [[ -n ${HETFS_EDITOR_OVERRIDE-} ]] &&
   command -v -- "$HETFS_EDITOR_OVERRIDE" >/dev/null 2>&1; then
  __hetfs_editor=$HETFS_EDITOR_OVERRIDE
  __hetfs_editor_override_valid=1
fi

# Preserve existing editor preferences unless an explicit override is valid.
if (( ! __hetfs_editor_override_valid )); then
  if [[ -n ${VISUAL-} ]]; then
    __hetfs_editor=$VISUAL
  elif [[ -n ${EDITOR-} ]]; then
    __hetfs_editor=$EDITOR
  else
    for __hetfs_editor_candidate in \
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
      if command -v -- "$__hetfs_editor_candidate" >/dev/null 2>&1; then
        __hetfs_editor=$__hetfs_editor_candidate
        break
      fi
    done
  fi
fi

# An explicit override controls both editor variables.
if (( __hetfs_editor_override_valid )); then
  EDITOR=$__hetfs_editor
  VISUAL=$__hetfs_editor
elif [[ -n $__hetfs_editor ]]; then
  # Fill only missing preferences.
  : "${EDITOR:="$__hetfs_editor"}"
  : "${VISUAL:="$EDITOR"}"
fi

[[ -n ${EDITOR-} ]] && export EDITOR
[[ -n ${VISUAL-} ]] && export VISUAL

# Provide a Vim-compatible command when Neovim is selected.
# Never replace an existing command, function, or alias.
if [[ ${__hetfs_editor##*/} == nvim ]] &&
   ! type -t vim >/dev/null 2>&1; then
  alias vim='nvim'
fi

unset __hetfs_editor
unset __hetfs_editor_override_valid
unset __hetfs_editor_candidate
