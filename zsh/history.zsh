# HETFS Shell Config — Zsh history.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# History limits
# ---------------------------------------------------------------------------

HISTSIZE=100000
SAVEHIST=100000

# ---------------------------------------------------------------------------
# History file
# ---------------------------------------------------------------------------

if [[ -n ${XDG_STATE_HOME-} &&
      -d "$XDG_STATE_HOME/zsh" &&
      -w "$XDG_STATE_HOME/zsh" ]]; then
  HISTFILE="$XDG_STATE_HOME/zsh/history"
else
  HISTFILE="${HOME}/.zsh_history"
fi

# ---------------------------------------------------------------------------
# History behavior
# ---------------------------------------------------------------------------

# Append history instead of replacing the history file.
setopt APPEND_HISTORY

# Share commands between concurrent Zsh sessions.
setopt SHARE_HISTORY

# Avoid storing duplicate or intentionally hidden commands.
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE

# Manage duplicate entries when the history limit is reached.
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
