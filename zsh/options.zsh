# HETFS Shell Config — Zsh history.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# History limits
# ---------------------------------------------------------------------------
#
# Preserve explicitly configured values.
# Apply HETFS defaults only when the variables are unset or empty.

: "${HISTSIZE:=100000}"
: "${SAVEHIST:=100000}"

# ---------------------------------------------------------------------------
# History file
# ---------------------------------------------------------------------------
#
# Preserve an explicitly configured HISTFILE.
# Prefer the XDG state location when its directory already exists and is
# writable. Never create directories during shell startup.

if [[ -z ${HISTFILE-} ]]; then
  if [[ -n ${XDG_STATE_HOME-} &&
        -d "$XDG_STATE_HOME/zsh" &&
        -w "$XDG_STATE_HOME/zsh" ]]; then
    HISTFILE="$XDG_STATE_HOME/zsh/history"
  elif [[ -n ${HOME-} ]]; then
    HISTFILE="$HOME/.zsh_history"
  fi
fi

# ---------------------------------------------------------------------------
# History behavior
# ---------------------------------------------------------------------------
#
# HETFS enables these options unless their corresponding controls are set
# to 0. Values other than 0 retain the HETFS default.
#
# Example:
#   HETFS_ZSH_SHARE_HISTORY=0

# Append history instead of replacing the history file.
if [[ ${HETFS_ZSH_APPEND_HISTORY-1} != 0 ]]; then
  setopt APPEND_HISTORY
else
  unsetopt APPEND_HISTORY
fi

# Share commands between concurrent Zsh sessions.
if [[ ${HETFS_ZSH_SHARE_HISTORY-1} != 0 ]]; then
  setopt SHARE_HISTORY
else
  unsetopt SHARE_HISTORY
fi

# Avoid storing consecutive duplicate commands.
if [[ ${HETFS_ZSH_HIST_IGNORE_DUPS-1} != 0 ]]; then
  setopt HIST_IGNORE_DUPS
else
  unsetopt HIST_IGNORE_DUPS
fi

# Ignore commands that begin with a space.
if [[ ${HETFS_ZSH_HIST_IGNORE_SPACE-1} != 0 ]]; then
  setopt HIST_IGNORE_SPACE
else
  unsetopt HIST_IGNORE_SPACE
fi

# Remove older duplicate entries first when history reaches its limit.
if [[ ${HETFS_ZSH_HIST_EXPIRE_DUPS_FIRST-1} != 0 ]]; then
  setopt HIST_EXPIRE_DUPS_FIRST
else
  unsetopt HIST_EXPIRE_DUPS_FIRST
fi

# Exclude duplicate entries from history search results.
if [[ ${HETFS_ZSH_HIST_FIND_NO_DUPS-1} != 0 ]]; then
  setopt HIST_FIND_NO_DUPS
else
  unsetopt HIST_FIND_NO_DUPS
fi

# Avoid saving duplicate entries to the history file.
if [[ ${HETFS_ZSH_HIST_SAVE_NO_DUPS-1} != 0 ]]; then
  setopt HIST_SAVE_NO_DUPS
else
  unsetopt HIST_SAVE_NO_DUPS
fi
