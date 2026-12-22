# HETFS Shell Config — Zsh history.
# SPDX-License-Identifier: MIT

HISTSIZE=100000
SAVEHIST=100000

if [[ -n ${XDG_STATE_HOME-} && -d "$XDG_STATE_HOME/zsh" ]]; then
  HISTFILE="$XDG_STATE_HOME/zsh/history"
else
  HISTFILE="${HOME}/.zsh_history"
fi

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
