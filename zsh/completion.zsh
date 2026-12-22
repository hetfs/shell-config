# HETFS Shell Config — native Zsh completion.
# SPDX-License-Identifier: MIT

autoload -Uz compinit

if [[ -n ${XDG_CACHE_HOME-} &&
      -d "$XDG_CACHE_HOME/zsh" &&
      -w "$XDG_CACHE_HOME/zsh" ]]; then
  compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
else
  compinit -D
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
