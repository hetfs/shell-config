# HETFS Shell Config — interactive Zsh configuration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Interactive boundary
# ---------------------------------------------------------------------------

[[ -o interactive ]] || return 0

# Set HETFS_ZSH_DISABLE=1 to skip this configuration.
[[ -n ${HETFS_ZSH_DISABLE-} ]] && return 0

# Avoid reinitializing a successfully loaded configuration.
(( ${+_HETFS_ZSHRC_INITIALIZED} )) && return 0

# ---------------------------------------------------------------------------
# Module initialization
# ---------------------------------------------------------------------------

() {
  local module
  local module_file
  local local_file
  local config_dir="${ZDOTDIR:-$HOME/.config/zsh}"

  local -a required_modules=(
    editor.zsh
    options.zsh
    history.zsh
    completion.zsh
  )

  local -a optional_modules=(
    eza-aliases.zsh
    aliases.zsh
    git-aliases.zsh
    docker-aliases.zsh
    ssh-aliases.zsh
    starship.zsh
    zoxide.zsh
    plugins.zsh
    fzf.zsh
  )

  # -------------------------------------------------------------------------
  # Required core modules
  # -------------------------------------------------------------------------

  for module in "${required_modules[@]}"; do
    module_file="${config_dir}/${module}"

    if [[ ! -r "$module_file" ]]; then
      print -u2 -- \
        "HETFS Zsh: required module is missing or unreadable: ${module_file}"
      return 1
    fi

    if ! source "$module_file"; then
      print -u2 -- "HETFS Zsh: required module failed: ${module_file}"
      return 1
    fi
  done

  # -------------------------------------------------------------------------
  # Optional application modules and integrations
  # -------------------------------------------------------------------------

  for module in "${optional_modules[@]}"; do
    module_file="${config_dir}/${module}"

    # Missing optional modules are skipped.
    [[ -r "$module_file" ]] || continue

    if ! source "$module_file"; then
      print -u2 -- "HETFS Zsh: optional module failed: ${module_file}"
    fi
  done

  # -------------------------------------------------------------------------
  # Required fallback prompt
  # -------------------------------------------------------------------------

  module_file="${config_dir}/prompt.zsh"

  if [[ ! -r "$module_file" ]]; then
    print -u2 -- \
      "HETFS Zsh: required module is missing or unreadable: ${module_file}"
    return 1
  fi

  if ! source "$module_file"; then
    print -u2 -- "HETFS Zsh: required module failed: ${module_file}"
    return 1
  fi

  # -------------------------------------------------------------------------
  # User-owned local configuration
  # -------------------------------------------------------------------------

  local_file="${config_dir}/local.zsh"

  if [[ -e "$local_file" || -L "$local_file" ]]; then
    if [[ ! -f "$local_file" || ! -r "$local_file" ]]; then
      print -u2 -- \
        "HETFS Zsh: local configuration is not a readable file: ${local_file}"
    elif ! source "$local_file"; then
      print -u2 -- "HETFS Zsh: local configuration failed: ${local_file}"
    fi
  fi

  # Mark initialization complete only after required modules succeed.
  typeset -g _HETFS_ZSHRC_INITIALIZED=1

  return 0
}
