# shellcheck shell=bash
# =============================================================================
# editor.bash
#
# SPDX-License-Identifier: MIT
#
# Resolve the preferred external editor.
#
# Priority:
#   1. Valid HETFS_EDITOR_OVERRIDE
#   2. Existing VISUAL
#   3. Existing EDITOR
#   4. First available editor:
#      nvim, vim, vi, code, codium, nano, micro,
#      notepad++, notepad
#
# Preserve existing user-defined commands and aliases.
# No installation or filesystem modification.
# =============================================================================

__hetfs_shell_config_editor_init() {
  local editor=""
  local editor_candidate=""
  local editor_override_valid=0
  local editor_override="${HETFS_EDITOR_OVERRIDE-}"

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
    elif type -P -- "$editor_override" >/dev/null 2>&1; then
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
        if type -P -- "$editor_candidate" >/dev/null 2>&1; then
          editor=$editor_candidate
          break
        fi
      done
    fi
  fi

  # An explicit valid override controls both editor variables.
  if (( editor_override_valid )); then
    EDITOR=$editor
    VISUAL=$editor
  elif [[ -n $editor ]]; then
    # Fill only missing preferences.
    : "${EDITOR:="$editor"}"
    : "${VISUAL:="$EDITOR"}"
  fi

  # Export configured editor preferences.
  [[ -n ${EDITOR-} ]] && export EDITOR
  [[ -n ${VISUAL-} ]] && export VISUAL

  # Provide a Vim-compatible command when Neovim is selected.
  # Never replace an existing command, function, or alias.
  if [[ ${editor##*/} == nvim ]] &&
     ! type -t vim >/dev/null 2>&1; then
    alias vim='nvim'
  fi

  return 0
}

__hetfs_shell_config_editor_init
unset -f __hetfs_shell_config_editor_init
