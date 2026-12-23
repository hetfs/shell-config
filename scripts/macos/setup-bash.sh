#!/usr/bin/env bash
# =============================================================================
# HETFS Shell Config — macOS Bash Setup
#
# SPDX-License-Identifier: MIT
#
# Install or upgrade Homebrew Bash, register it as an approved login shell,
# configure the user's Bash login profile, and select it as the login shell.
#
# Requirements:
#   - macOS
#   - Homebrew
#   - Bash 3.2+ (macOS system Bash is sufficient)
#   - sudo access for /etc/shells registration
#
# Run as the normal user. Do not run with sudo.
#
# This is an explicit provisioning operation. It must never run during
# shell startup.
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

log() {
  printf '==> %s\n' "$*"
}

warn() {
  printf 'warning: %s\n' "$*" >&2
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

# -----------------------------------------------------------------------------
# Temporary file cleanup
# -----------------------------------------------------------------------------

tmp_base=""
tmp_new=""

cleanup() {
  [[ -n ${tmp_base-} ]] && rm -f "$tmp_base"
  [[ -n ${tmp_new-} ]] && rm -f "$tmp_new"
}

trap cleanup EXIT
trap 'exit 1' HUP INT TERM

# -----------------------------------------------------------------------------
# Platform validation
# -----------------------------------------------------------------------------

if [[ $(uname -s) != Darwin ]]; then
  die "this script supports macOS only"
fi

if [[ $EUID -eq 0 ]]; then
  die "run as your normal user, not with sudo"
fi

if [[ -z ${HOME-} || ! -d $HOME ]]; then
  die "HOME is unset or does not reference a directory"
fi

user=$(id -un) || die "could not determine the current user"

# -----------------------------------------------------------------------------
# Homebrew discovery
# -----------------------------------------------------------------------------

find_brew() {
  local candidate

  candidate=$(command -v brew 2>/dev/null || true)

  if [[ -n $candidate && -x $candidate ]]; then
    printf '%s\n' "$candidate"
    return 0
  fi

  for candidate in \
    /opt/homebrew/bin/brew \
    /usr/local/bin/brew
  do
    if [[ -x $candidate ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

brew_bin=$(find_brew) ||
  die "Homebrew not found; install it from https://brew.sh"

# -----------------------------------------------------------------------------
# Login profile selection
# -----------------------------------------------------------------------------

profile=""

select_profile() {
  local candidate

  # Bash reads the first existing login profile in this order.
  for candidate in \
    "$HOME/.bash_profile" \
    "$HOME/.bash_login" \
    "$HOME/.profile"
  do
    if [[ -e $candidate || -L $candidate ]]; then
      if [[ ! -f $candidate || -L $candidate ]]; then
        die "login profile is not a regular file: $candidate"
      fi

      if [[ ! -r $candidate || ! -w $candidate ]]; then
        die "login profile is not readable and writable: $candidate"
      fi

      profile=$candidate
      break
    fi
  done

  # Create .bash_profile when no login profile exists.
  if [[ -z $profile ]]; then
    profile="$HOME/.bash_profile"
  fi

  local profile_dir="${profile%/*}"

  [[ -d $profile_dir && -w $profile_dir ]] ||
    die "login profile directory is not writable: $profile_dir"
}

select_profile

# -----------------------------------------------------------------------------
# Homebrew Bash installation
# -----------------------------------------------------------------------------

install_bash() {
  log "Updating Homebrew metadata"
  "$brew_bin" update

  if "$brew_bin" list --formula bash >/dev/null 2>&1; then
    log "Upgrading Homebrew Bash"
    "$brew_bin" upgrade bash
  else
    log "Installing Homebrew Bash"
    "$brew_bin" install bash
  fi
}

install_bash

# Resolve the formula-specific prefix instead of assuming the Homebrew
# installation directory.
brew_bash_prefix=$("$brew_bin" --prefix bash) ||
  die "could not resolve the Homebrew Bash prefix"

new_bash="${brew_bash_prefix%/}/bin/bash"

[[ -x $new_bash ]] ||
  die "Homebrew Bash executable is missing: $new_bash"

# Verify the minimum supported version.
if ! "$new_bash" -c \
  '(( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4) ))' \
  >/dev/null 2>&1
then
  die "Bash 4.4 or newer is required: $new_bash"
fi

log "Verified Bash: $("$new_bash" --version | sed -n '1p')"

# -----------------------------------------------------------------------------
# Register Bash as an approved login shell
# -----------------------------------------------------------------------------

register_shell() {
  [[ -r /etc/shells ]] ||
    die "/etc/shells is not readable"

  if grep -qxF "$new_bash" /etc/shells; then
    log "Bash is already registered in /etc/shells"
    return 0
  fi

  command -v sudo >/dev/null 2>&1 ||
    die "sudo is required to update /etc/shells"

  log "Registering $new_bash in /etc/shells"

  printf '%s\n' "$new_bash" |
    sudo tee -a /etc/shells >/dev/null ||
    die "could not register Bash in /etc/shells"

  grep -qxF "$new_bash" /etc/shells ||
    die "Bash registration could not be verified"
}

register_shell

# -----------------------------------------------------------------------------
# Login profile configuration
# -----------------------------------------------------------------------------

configure_profile() {
  local start_marker='# >>> HETFS macOS Bash >>>'
  local end_marker='# <<< HETFS macOS Bash <<<'
  local profile_mode
  local backup
  local timestamp
  local backup_index=1
  local load_bashrc=1
  local brew_command
  local last_byte

  log "Preparing login profile: $profile"

  tmp_base=$(mktemp "${profile}.hetfs.XXXXXX") ||
    die "could not create temporary profile file"

  tmp_new=$(mktemp "${profile}.hetfs.XXXXXX") ||
    die "could not create temporary output file"

  # Remove the previous managed block while preserving all user content.
  if [[ -f $profile ]]; then
    if ! awk \
      -v start="$start_marker" \
      -v end="$end_marker" '
        $0 == start {
          if (inside || starts != 0) {
            malformed = 1
          }

          inside = 1
          starts++
          next
        }

        $0 == end {
          if (!inside || ends != 0) {
            malformed = 1
          }

          inside = 0
          ends++
          next
        }

        !inside {
          print
        }

        END {
          if (inside || starts != ends || malformed) {
            exit 2
          }
        }
      ' "$profile" > "$tmp_base"
    then
      die "managed profile markers are malformed: $profile"
    fi

    profile_mode=$(stat -f '%Lp' "$profile") ||
      die "could not determine profile permissions"
  else
    : > "$tmp_base"
    profile_mode=600
  fi

  # Detect an existing active .bashrc source statement outside the managed
  # block. Avoid adding a duplicate source operation.
  if grep -Ev '^[[:space:]]*#' "$tmp_base" |
    grep -Eq '(^|[;&|]|then[[:space:]])[[:space:]]*(source|\.)[[:space:]].*\.bashrc'
  then
    load_bashrc=0
  fi

  # Ensure the managed block starts on a new line.
  if [[ -s $tmp_base ]]; then
    last_byte=$(
      tail -c 1 "$tmp_base" |
        od -An -t x1 |
        tr -d '[:space:]'
    )

    if [[ $last_byte != 0a ]]; then
      printf '\n' >> "$tmp_base"
    fi
  fi

  # Escape the Homebrew executable path for shell use.
  brew_command=$(printf '%q' "$brew_bin")

  {
    cat "$tmp_base"

    printf '%s\n' "$start_marker"
    printf 'eval "$(%s shellenv)"\n' "$brew_command"

    if [[ $load_bashrc -eq 1 ]]; then
      printf '%s\n' \
        'if [ -n "${BASH_VERSION-}" ] && [ -f "$HOME/.bashrc" ]; then' \
        '  . "$HOME/.bashrc"' \
        'fi'
    fi

    printf '%s\n' "$end_marker"
  } > "$tmp_new"

  chmod "$profile_mode" "$tmp_new" ||
    die "could not preserve login profile permissions"

  # Avoid unnecessary backups and replacements.
  if [[ -f $profile ]] && cmp -s "$profile" "$tmp_new"; then
    log "Login profile is already configured"
    return 0
  fi

  # Preserve the original profile before replacing it.
  if [[ -f $profile ]]; then
    timestamp=$(date +%Y%m%d%H%M%S)
    backup="${profile}.bak.${timestamp}"

    while [[ -e $backup ]]; do
      backup="${profile}.bak.${timestamp}.${backup_index}"
      backup_index=$((backup_index + 1))
    done

    cp -p "$profile" "$backup" ||
      die "could not back up login profile"

    log "Created backup: $backup"
  fi

  # The temporary file is in the same directory, allowing an atomic rename.
  mv -f "$tmp_new" "$profile" ||
    die "could not update login profile"

  tmp_new=""

  log "Updated login profile: $profile"
}

configure_profile

# -----------------------------------------------------------------------------
# Login shell configuration
# -----------------------------------------------------------------------------

get_login_shell() {
  dscl . -read "/Users/$user" UserShell 2>/dev/null |
    sed -n 's/^UserShell: //p'
}

set_login_shell() {
  local current

  current=$(get_login_shell) ||
    die "could not determine the current login shell"

  [[ -n $current ]] ||
    die "the current login shell could not be resolved"

  if [[ $current == "$new_bash" ]]; then
    log "Homebrew Bash is already the login shell"
    return 0
  fi

  command -v chsh >/dev/null 2>&1 ||
    die "chsh is not available"

  log "Changing login shell from $current to $new_bash"

  chsh -s "$new_bash" ||
    die "could not change the login shell"

  current=$(get_login_shell) ||
    die "could not verify the updated login shell"

  [[ $current == "$new_bash" ]] ||
    die "login shell verification failed: $current"
}

set_login_shell

# -----------------------------------------------------------------------------
# Completion
# -----------------------------------------------------------------------------

log "Homebrew Bash setup completed"
log "Bash executable: $new_bash"
log "Login profile: $profile"
log "Login shell: $new_bash"
log "Open a new terminal session to use the updated login shell"
