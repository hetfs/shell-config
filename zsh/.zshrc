# HETFS Shell Config — interactive Zsh configuration.
# SPDX-License-Identifier: MIT

# Interactive boundary.
[[ -o interactive ]] || return 0

# Set HETFS_ZSH_DISABLE=1 to skip this configuration.
[[ -n ${HETFS_ZSH_DISABLE-} ]] && return 0

_hetfs_zsh_load_module() {
  local module="$1"
  local module_file="${ZDOTDIR:-$HOME}/$module"

  if [[ ! -r "$module_file" ]]; then
    print -u2 -- "HETFS Zsh: required module is not readable: $module_file"
    return 1
  fi

  source "$module_file"
}

_hetfs_zsh_load_module options.zsh || true
_hetfs_zsh_load_module history.zsh || true
_hetfs_zsh_load_module completion.zsh || true

unfunction _hetfs_zsh_load_module
