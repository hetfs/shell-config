# HETFS Shell Config — Zsh plugin integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Plugin update command
# ---------------------------------------------------------------------------

# Preserve an existing user-defined command.
if (( ! ${+functions[zplugin-update]} &&
      ! ${+aliases[zplugin-update]} )); then

  zplugin-update() {
    local plugin_dir="${ZDOTDIR:-$HOME/.config/zsh}/plugins"
    local plugin
    local plugin_path
    local failed=0

    local -a plugins=(
      zsh-vi-mode
      zsh-autosuggestions
      zsh-history-substring-search
      fast-syntax-highlighting
    )

    if (( ! $+commands[git] )); then
      print -u2 -- "HETFS Zsh: Git is required to update plugins."
      return 1
    fi

    if [[ ! -d "$plugin_dir" ]]; then
      print -- "HETFS Zsh: plugin directory does not exist."
      return 0
    fi

    for plugin in "${plugins[@]}"; do
      plugin_path="${plugin_dir}/${plugin}"

      # Missing optional plugins are not errors.
      [[ -d "$plugin_path" ]] || continue

      # Do not run Git in arbitrary directories.
      if ! command git -C "$plugin_path" \
        rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        print -u2 -- "HETFS Zsh: skipping non-Git plugin directory: ${plugin}"
        failed=1
        continue
      fi

      print -- "Updating ${plugin}..."

      if ! command git -C "$plugin_path" pull --ff-only; then
        print -u2 -- "HETFS Zsh: failed to update ${plugin}"
        failed=1
      fi
    done

    return "$failed"
  }
fi

# ---------------------------------------------------------------------------
# Plugin initialization
# ---------------------------------------------------------------------------

() {
  local plugin_dir="${ZDOTDIR:-$HOME/.config/zsh}/plugins"
  local plugin
  local plugin_path
  local plugin_file
  local entrypoint

  local -A plugin_entrypoints=(
    [zsh-vi-mode]="zsh-vi-mode.zsh"
    [zsh-autosuggestions]="zsh-autosuggestions.zsh"
    [zsh-history-substring-search]="zsh-history-substring-search.zsh"
    [fast-syntax-highlighting]="fast-syntax-highlighting.plugin.zsh"
  )

  # Load plugins in a deterministic order.
  # Syntax highlighting remains last.
  local -a plugin_order=(
    zsh-vi-mode
    zsh-autosuggestions
    zsh-history-substring-search
    fast-syntax-highlighting
  )

  # Track successfully initialized plugins across module re-sourcing.
  typeset -gA _HETFS_ZSH_LOADED_PLUGINS

  for plugin in "${plugin_order[@]}"; do
    plugin_path="${plugin_dir}/${plugin}"
    entrypoint="${plugin_entrypoints[$plugin]}"
    plugin_file="${plugin_path}/${entrypoint}"

    # Missing optional plugins are skipped.
    [[ -d "$plugin_path" ]] || continue

    # Do not source the same plugin more than once.
    (( ${+_HETFS_ZSH_LOADED_PLUGINS[$plugin]} )) && continue

    if [[ ! -r "$plugin_file" ]]; then
      print -u2 -- \
        "HETFS Zsh: plugin entrypoint is missing or unreadable: ${plugin_file}"
      continue
    fi

    # Record successful initialization only.
    if source "$plugin_file"; then
      _HETFS_ZSH_LOADED_PLUGINS[$plugin]=1
    else
      print -u2 -- "HETFS Zsh: failed to initialize plugin: ${plugin}"
    fi
  done
}
