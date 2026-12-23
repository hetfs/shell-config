#!/bin/bash
# Install the latest Homebrew Bash on macOS and make it the login shell.
# Compatible with the system Bash 3.2. Safe to run more than once.
set -euo pipefail

log() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

find_brew() {
  local candidate
  if command -v brew 2>/dev/null; then
    return 0
  fi
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $candidate ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

install_bash() {
  log "Installing or upgrading Bash"
  "$brew_bin" update
  if "$brew_bin" list --formula bash >/dev/null 2>&1; then
    "$brew_bin" upgrade bash
  else
    "$brew_bin" install bash
  fi
}

register_shell() {
  if ! grep -qxF "$new_bash" /etc/shells; then
    log "Adding $new_bash to /etc/shells (sudo required)"
    printf '\n%s\n' "$new_bash" | sudo tee -a /etc/shells >/dev/null
  fi
}

configure_profile() {
  local profile="$HOME/.bash_profile" file
  local marker='# >>> HETFS macOS Bash >>>'
  local sources_bashrc='^[^#]*(\.|source)[[:space:]].*\.bashrc'

  # Use the first file that a Bash login shell would read
  for file in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do
    if [[ -f $file ]]; then
      profile=$file
      break
    fi
  done

  if grep -qF "$marker" "$profile" 2>/dev/null; then
    log "$profile is already configured"
    return 0
  fi

  local load_bashrc=1
  if grep -Eq "$sources_bashrc" "$profile" 2>/dev/null; then
    load_bashrc=0
  fi

  if [[ -f $profile ]]; then
    cp -p "$profile" "$profile.bak.$(date +%Y%m%d%H%M%S)"
  fi

  log "Updating $profile"
  {
    printf '\n%s\n' "$marker"
    printf 'eval "$(%s shellenv)"\n' "$brew_bin"
    if [[ $load_bashrc -eq 1 ]]; then
      printf '%s\n' \
        'if [ -n "${BASH_VERSION-}" ] && [ -f "$HOME/.bashrc" ]; then' \
        '  . "$HOME/.bashrc"' \
        'fi'
    fi
    printf '%s\n' '# <<< HETFS macOS Bash <<<'
  } >>"$profile"
}

set_login_shell() {
  local current
  current=$(dscl . -read "/Users/$(id -un)" UserShell | awk '{print $2}')
  if [[ $current != "$new_bash" ]]; then
    log "Changing login shell from $current (password required)"
    chsh -s "$new_bash"
  fi
}

[[ $(uname -s) == Darwin ]] || die "this script is for macOS only"
[[ $EUID -ne 0 ]] || die "run as your normal user, not with sudo"

brew_bin=$(find_brew) || die "Homebrew not found; install it from https://brew.sh"

install_bash

new_bash="$("$brew_bin" --prefix)/bin/bash"
[[ -x $new_bash ]] || die "$new_bash is missing"
"$new_bash" -c '((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4)))' ||
  die "Bash 4.4 or newer is required"

register_shell
configure_profile
set_login_shell

log "Done: $("$new_bash" --version | head -n 1)"
log "Open a new terminal window to use it"
