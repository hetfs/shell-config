# HETFS Shell Config — Eza integration.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Integration controls
# ---------------------------------------------------------------------------

[[ -n ${HETFS_ZSH_DISABLE_EZA-} ]] && return 0

# Eza is an optional external dependency.
(( $+commands[eza] )) || return 0

# Avoid repeating successful initialization.
(( ${+_HETFS_ZSH_EZA_INITIALIZED} )) && return 0

# ---------------------------------------------------------------------------
# Configuration precedence
# ---------------------------------------------------------------------------
#
# user (default):
#   Preserve existing user aliases and functions.
#
# hetfs:
#   HETFS definitions take precedence over conflicting aliases and functions.
#
# Invalid values:
#   Warn and fall back to user precedence.
#
# External executables do not participate in ownership decisions.

() {
  local precedence="${HETFS_CONFIG_PRECEDENCE:-user}"
  local config_dir

  case "$precedence" in
    user|hetfs)
      ;;
    *)
      print -u2 -- \
        "HETFS Zsh: invalid HETFS_CONFIG_PRECEDENCE '${precedence}'; using 'user'."
      precedence=user
      ;;
  esac

  # -------------------------------------------------------------------------
  # Configuration directory
  # -------------------------------------------------------------------------

  if [[ -z ${EZA_CONFIG_DIR-} && -n ${HOME-} ]]; then
    export EZA_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/eza"
  fi

  # -------------------------------------------------------------------------
  # Standard directory-listing aliases
  # -------------------------------------------------------------------------

  # ls
  if [[ "$precedence" == hetfs ]]; then
    unalias ls 2>/dev/null
    unfunction ls 2>/dev/null
  fi

  if (( ! $+aliases[ls] && ! $+functions[ls] )); then
    alias ls='eza --icons=auto'
  fi

  # ll
  if [[ "$precedence" == hetfs ]]; then
    unalias ll 2>/dev/null
    unfunction ll 2>/dev/null
  fi

  if (( ! $+aliases[ll] && ! $+functions[ll] )); then
    alias ll='eza -lh --git --icons=auto'
  fi

  # la
  if [[ "$precedence" == hetfs ]]; then
    unalias la 2>/dev/null
    unfunction la 2>/dev/null
  fi

  if (( ! $+aliases[la] && ! $+functions[la] )); then
    alias la='eza -lah --git --icons=auto'
  fi

  # l
  if [[ "$precedence" == hetfs ]]; then
    unalias l 2>/dev/null
    unfunction l 2>/dev/null
  fi

  if (( ! $+aliases[l] && ! $+functions[l] )); then
    alias l='eza --oneline --icons=auto'
  fi

  # -------------------------------------------------------------------------
  # Additional Eza commands
  # -------------------------------------------------------------------------

  # General listing.
  if [[ "$precedence" == hetfs ]]; then
    unalias eza-ls 2>/dev/null
    unfunction eza-ls 2>/dev/null
  fi

  if (( ! $+aliases[eza-ls] && ! $+functions[eza-ls] )); then
    function eza-ls {
      command eza --icons=auto "$@"
    }
  fi

  # Depth-limited tree.
  if [[ "$precedence" == hetfs ]]; then
    unalias lt 2>/dev/null
    unfunction lt 2>/dev/null
  fi

  if (( ! $+aliases[lt] && ! $+functions[lt] )); then
    function lt {
      command eza --tree --level=2 --icons=auto "$@"
    }
  fi

  # Git-aware tree.
  if [[ "$precedence" == hetfs ]]; then
    unalias treeg 2>/dev/null
    unfunction treeg 2>/dev/null
  fi

  if (( ! $+aliases[treeg] && ! $+functions[treeg] )); then
    function treeg {
      command eza --tree --git --icons=auto "$@"
    }
  fi

  # Sort by modification time.
  if [[ "$precedence" == hetfs ]]; then
    unalias llt 2>/dev/null
    unfunction llt 2>/dev/null
  fi

  if (( ! $+aliases[llt] && ! $+functions[llt] )); then
    function llt {
      command eza -lh --git --icons=auto --sort=modified "$@"
    }
  fi

  # Sort by size.
  if [[ "$precedence" == hetfs ]]; then
    unalias lls 2>/dev/null
    unfunction lls 2>/dev/null
  fi

  if (( ! $+aliases[lls] && ! $+functions[lls] )); then
    function lls {
      command eza -lh --git --icons=auto --sort=size "$@"
    }
  fi

  # Directories only.
  if [[ "$precedence" == hetfs ]]; then
    unalias lsd 2>/dev/null
    unfunction lsd 2>/dev/null
  fi

  if (( ! $+aliases[lsd] && ! $+functions[lsd] )); then
    function lsd {
      command eza -D --icons=auto "$@"
    }
  fi

  # -------------------------------------------------------------------------
  # Diagnostics
  # -------------------------------------------------------------------------

  if [[ "$precedence" == hetfs ]]; then
    unalias eza-info 2>/dev/null
    unfunction eza-info 2>/dev/null
  fi

  if (( ! $+aliases[eza-info] && ! $+functions[eza-info] )); then
    function eza-info {
      emulate -L zsh

      local config_dir="${EZA_CONFIG_DIR-}"
      local theme_file

      if [[ -z "$config_dir" ]]; then
        if [[ -n ${XDG_CONFIG_HOME-} ]]; then
          config_dir="${XDG_CONFIG_HOME}/eza"
        elif [[ -n ${HOME-} ]]; then
          config_dir="${HOME}/.config/eza"
        fi
      fi

      if [[ -n "$config_dir" ]]; then
        theme_file="${config_dir}/theme.yml"
      else
        theme_file=""
      fi

      printf 'Executable: %s\n' "$commands[eza]"
      printf 'Version:    '
      command eza --version

      if [[ -n "$config_dir" ]]; then
        printf 'Config:     %s\n' "$config_dir"
        printf 'Theme:      %s\n' "$theme_file"

        if [[ -f "$theme_file" ]]; then
          print -- 'Theme status: Available'
        else
          print -- 'Theme status: Missing'
        fi
      else
        print -- 'Config:     Not configured'
        print -- 'Theme:      Not configured'
        print -- 'Theme status: Unknown'
      fi
    }
  fi

  if [[ "$precedence" == hetfs ]]; then
    unalias eza-test 2>/dev/null
    unfunction eza-test 2>/dev/null
  fi

  if (( ! $+aliases[eza-test] && ! $+functions[eza-test] )); then
    function eza-test {
      command eza --icons=auto --git --header "$@"
    }
  fi

  # -------------------------------------------------------------------------
  # Completion marker
  # -------------------------------------------------------------------------

  typeset -g _HETFS_ZSH_EZA_INITIALIZED=1
}
