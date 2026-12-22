# HETFS Shell Config
# eza aliases
#
# Requirements:
#   eza
#
# Optional:
#   Nerd Font for icons

if (( $+commands[eza] )); then
  alias ls='eza --icons=auto'
  alias ll='eza --icons=auto --long --header --group-directories-first'
  alias la='eza --icons=auto --long --header --group-directories-first --all'
  alias lt='eza --icons=auto --tree'
  alias lta='eza --icons=auto --tree --all'
  alias l='eza --icons=auto --oneline'
fi
