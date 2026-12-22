# shellcheck shell=bash
# =============================================================================
# .bashrc
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash configuration. Safe to source repeatedly.
# No network access, no installation, no destructive operations.
#
# Targets Bash 4.4+ on Linux, macOS, WSL, and Git Bash.
#
# Extension points:
#   - ~/.config/bash/local.bash   sourced at the end if present.
#   - BASHRC_DISABLE=1            set before sourcing to skip loading.
#
# =============================================================================

# --- Interactive guard -------------------------------------------------------

case $- in
  *i*) ;;
  *)   return 0 ;;
esac

# --- Escape hatch ------------------------------------------------------------

if [[ -n ${BASHRC_DISABLE-} ]]; then
  return 0
fi

# --- Version check -----------------------------------------------------------

if (( BASH_VERSINFO[0] < 4 ||
      (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
  printf >&2 '.bashrc: Bash 4.4+ required; found %s.\n' "$BASH_VERSION"
  return 1
fi

# --- PATH --------------------------------------------------------------------

__bashrc_prepend_path() {
  local dir="$1"

  [[ -n $dir && -d $dir ]] || return 0

  case ":${PATH-}:" in
    *":$dir:"*) ;;
    *) PATH="${dir}${PATH:+:$PATH}" ;;
  esac
}

# Homebrew: detect without assuming a single installation prefix.
for __bashrc_prefix in \
  "${HOMEBREW_PREFIX-}" \
  /opt/homebrew \
  /usr/local \
  /home/linuxbrew/.linuxbrew
do
  [[ -n $__bashrc_prefix ]] || continue
  [[ -x $__bashrc_prefix/bin/brew ]] || continue

  export HOMEBREW_PREFIX="$__bashrc_prefix"

  __bashrc_prepend_path "$HOMEBREW_PREFIX/sbin"
  __bashrc_prepend_path "$HOMEBREW_PREFIX/bin"
  break
done

# User binaries take precedence over system paths.
# Final order: ~/.local/bin → ~/bin → Homebrew bin → Homebrew sbin → inherited PATH.
if [[ -n ${HOME-} ]]; then
  __bashrc_prepend_path "$HOME/bin"
  __bashrc_prepend_path "$HOME/.local/bin"
fi

export PATH

unset __bashrc_prefix

# __bashrc_prepend_path is intentionally left defined so local.bash can reuse it.

# --- Shell options -----------------------------------------------------------

# Conservative defaults.
shopt -s \
  histappend \
  checkwinsize \
  cmdhist \
  no_empty_cmd_completion

# Common but mildly surprising options. Remove lines to disable.
shopt -s \
  autocd \
  cdspell \
  dirspell \
  globstar

# --- History -----------------------------------------------------------------

HISTCONTROL='ignoreboth:erasedups'
HISTSIZE=100000
HISTFILESIZE=200000
HISTTIMEFORMAT='%F %T  '

export HISTCONTROL HISTSIZE HISTFILESIZE HISTTIMEFORMAT

# --- Prompt ------------------------------------------------------------------

# __bashrc_prompt rewrites PS1 on every prompt, preserving the exit status of
# the previous command. history -a (paired with histappend above) keeps
# multiple sessions consistent.
#
# To override the prompt from local.bash, replace PROMPT_COMMAND or redefine
# __bashrc_prompt. Assigning PS1 alone will be overwritten on the next prompt.

__bashrc_prompt() {
  local status=$?
  local marker=''

  history -a

  if (( status != 0 )); then
    marker="\[\e[31m\]${status}\[\e[0m\] "
  fi

  PS1=$marker

  if [[ -n ${VIRTUAL_ENV-} ]]; then
    PS1+="(${VIRTUAL_ENV##*/}) "
  fi

  PS1+='\[\e[32m\]\u@\h\[\e[0m\]:'
  PS1+='\[\e[34m\]\w\[\e[0m\]\$ '

  return "$status"
}

# Register __bashrc_prompt while preserving existing PROMPT_COMMAND entries.
# Bash 5.1+ exposes PROMPT_COMMAND as an array; older versions use a string.
if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == "declare -a"* ]]; then

  __bashrc_prompt_registered=false

  for __bashrc_hook in "${PROMPT_COMMAND[@]}"; do
    if [[ $__bashrc_hook == "__bashrc_prompt" ]]; then
      __bashrc_prompt_registered=true
      break
    fi
  done

  if [[ $__bashrc_prompt_registered == false ]]; then
    PROMPT_COMMAND=(__bashrc_prompt "${PROMPT_COMMAND[@]}")
  fi

  unset __bashrc_prompt_registered __bashrc_hook

elif [[ ! ${PROMPT_COMMAND-} =~ (^|[;\ ])__bashrc_prompt([;\ ]|$) ]]; then
  PROMPT_COMMAND="__bashrc_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi

# --- Aliases -----------------------------------------------------------------

# Colorize ls only if the installed ls supports it.
if command ls --color=auto -d . >/dev/null 2>&1; then
  alias ls='ls --color=auto'
else
  export CLICOLOR=1
fi

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias ..='cd ..'
alias ...='cd ../..'

# --- Completion --------------------------------------------------------------

if ! shopt -oq posix && [[ -z ${BASH_COMPLETION_VERSINFO+x} ]]; then
  for __bashrc_completion in \
    "${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh}" \
    /usr/share/bash-completion/bash_completion \
    /etc/bash_completion
  do
    [[ -n $__bashrc_completion && -r $__bashrc_completion ]] || continue

    # shellcheck disable=SC1090
    . "$__bashrc_completion"
    break
  done
fi

unset __bashrc_completion

# --- Local overrides ---------------------------------------------------------

if [[ -n ${HOME-} ]]; then
  __bashrc_local="${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash"

  if [[ -r $__bashrc_local ]]; then
    # shellcheck disable=SC1090
    . "$__bashrc_local"
  fi

  unset __bashrc_local
fi
