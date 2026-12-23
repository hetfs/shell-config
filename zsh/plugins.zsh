# HETFS Shell Config — Zsh plugin integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Plugin directory
# ---------------------------------------------------------------------------

ZPLUGINDIR="${ZDOTDIR:-$HOME/.config/zsh}/plugins"

# Track successfully initialized plugins across module re-sourcing.
typeset -gA _HETFS_ZSH_LOADED_PLUGINS

# ---------------------------------------------------------------------------
# Plugin loader
# ---------------------------------------------------------------------------

_hetfs_zsh_load_plugin() {
  local repository="$1"
  local plugin="$2"
  local entrypoint="$3"
  local plugin_path="${ZPLUGINDIR}/${plugin}"
  local plugin_file="${plugin_path}/${entrypoint}"

  # Do not initialize the same plugin more than once.
  (( ${+_HETFS_ZSH_LOADED_PLUGINS[$plugin]} )) && return 0

  if [[ ! -d "$plugin_path" ]]; then
    return 0
  fi

  if [[ ! -r "$plugin_file" ]]; then
    print -u2 -- "HETFS Zsh: plugin entrypoint is missing or unreadable: ${plugin_file}"
    return 1
  fi

  # Mark the plugin loaded only when sourcing succeeds.
  if source "$plugin_file"; then
    _HETFS_ZSH_LOADED_PLUGINS[$plugin]=1
    return 0
  fi

  print -u2 -- "HETFS Zsh: failed to initialize plugin: ${plugin}"
  return 1
}

# ---------------------------------------------------------------------------
# Plugin update
# ---------------------------------------------------------------------------

zplugin-update() {
  local plugin_path
  local failed=0

  if (( ! $+commands[git] )); then
    print -u2 -- "HETFS Zsh: Git is required to update plugins."
    return 1
  fi

  if [[ ! -d "$ZPLUGINDIR" ]]; then
    print -- "HETFS Zsh: plugin directory does not exist."
    return 0
  fi

  for plugin_path in "$ZPLUGINDIR"/*(/N); do
    print -- "Updating ${plugin_path:t}..."

    if ! git -C "$plugin_path" pull --ff-only; then
      print -u2 -- "HETFS Zsh: failed to update ${plugin_path:t}"
      failed=1
    fi
  done

  return "$failed"
}

# ---------------------------------------------------------------------------
# Plugin initialization
# ---------------------------------------------------------------------------

# Autosuggestions.
_hetfs_zsh_load_plugin \
  zsh-users \
  zsh-autosuggestions \
  zsh-autosuggestions.zsh || true

# History substring search.
_hetfs_zsh_load_plugin \
  zsh-users \
  zsh-history-substring-search \
  zsh-history-substring-search.zsh || true

# Vi mode.
_hetfs_zsh_load_plugin \
  jeffreytse \
  zsh-vi-mode \
  zsh-vi-mode.zsh || true

# Syntax highlighting.
# Keep this plugin last in the plugin initialization sequence.
_hetfs_zsh_load_plugin \
  zdharma-continuum \
  fast-syntax-highlighting \
  fast-syntax-highlighting.plugin.zsh || true
