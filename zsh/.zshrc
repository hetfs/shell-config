# HETFS Shell Config — interactive Zsh configuration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Interactive boundary
# ---------------------------------------------------------------------------

# Do not configure non-interactive shells.
[[ -o interactive ]] || return 0

# Set HETFS_ZSH_DISABLE=1 to skip this configuration.
[[ -n ${HETFS_ZSH_DISABLE-} ]] && return 0

# ---------------------------------------------------------------------------
# Module loaders
# ---------------------------------------------------------------------------

_hetfs_zsh_load_module() {
  local module="$1"
  local module_file="${ZDOTDIR:-$HOME}/$module"

  if [[ ! -r "$module_file" ]]; then
    print -u2 -- "HETFS Zsh: required module is not readable: $module_file"
    return 1
  fi

  source "$module_file"
}

_hetfs_zsh_load_optional_module() {
  local module="$1"
  local module_file="${ZDOTDIR:-$HOME}/$module"

  [[ -r "$module_file" ]] || return 0

  source "$module_file"
}

# ---------------------------------------------------------------------------
# Core configuration
# ---------------------------------------------------------------------------

# Required modules must load successfully.
_hetfs_zsh_load_module options.zsh || return 1
_hetfs_zsh_load_module history.zsh || return 1
_hetfs_zsh_load_module completion.zsh || return 1

# ---------------------------------------------------------------------------
# Native command aliases
# ---------------------------------------------------------------------------

_hetfs_zsh_load_optional_module eza-aliases.zsh
_hetfs_zsh_load_optional_module git-aliases.zsh
_hetfs_zsh_load_optional_module docker-aliases.zsh
_hetfs_zsh_load_optional_module ssh-aliases.zsh

# ---------------------------------------------------------------------------
# Optional command integrations
# ---------------------------------------------------------------------------

_hetfs_zsh_load_optional_module starship.bash
_hetfs_zsh_load_optional_module zoxide.zsh
_hetfs_zsh_load_optional_module fzf.zsh

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

unfunction _hetfs_zsh_load_module
unfunction _hetfs_zsh_load_optional_module
