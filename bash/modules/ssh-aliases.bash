# shellcheck shell=bash
# =============================================================================
# ssh-aliases.bash
#
# SPDX-License-Identifier: MIT
#
# SSH convenience aliases and helper functions.
#
# Requirements:
#   - Bash 4.4+
#   - OpenSSH client
#
# Optional utilities:
#   - ssh-copy-id
#   - ssh-agent
#   - ssh-add
#   - ssh-keygen
#
# Responsibilities:
#   - Provide configurable SSH defaults.
#   - Wrap the native SSH command.
#   - Provide connection and tunnelling helpers.
#   - Provide SSH agent and key-management helpers.
#   - Inspect SSH configuration and discover configured hosts.
#   - Provide Bash host completion.
#
# This module does not:
#   - Install or update SSH software.
#   - Generate or modify SSH keys automatically.
#   - Modify ~/.ssh/config or known_hosts.
#   - Start an SSH agent automatically.
#   - Establish network connections during startup.
# =============================================================================

# --- SSH availability --------------------------------------------------------

command -v ssh >/dev/null 2>&1 || return 0

# --- Idempotency -------------------------------------------------------------

if [[ -n ${__HETFS_SSH_ALIASES_LOADED-} ]]; then
  return 0
fi

__HETFS_SSH_ALIASES_LOADED=1

# --- Configuration defaults --------------------------------------------------

: "${SSH_DEFAULT_USER:=}"
: "${SSH_DEFAULT_IDENTITY:=}"
: "${SSH_DEFAULT_PORT:=22}"

# Options applied to every invocation through the SSH wrapper.
SSH_COMMON_OPTS=(
  -o "ServerAliveInterval=30"
  -o "ServerAliveCountMax=3"
  -o "AddKeysToAgent=yes"
  -o "Compression=yes"
)

# --- SSH command wrapper -----------------------------------------------------

# Inject common options and configurable connection defaults.
#
# A default username is applied only when the first argument is a bare
# hostname. Explicit user@host targets and SSH options remain unchanged.
ssh() {
  local args=()
  local first

  args=("${SSH_COMMON_OPTS[@]}")

  if [[ -n $SSH_DEFAULT_IDENTITY ]]; then
    args+=(-i "$SSH_DEFAULT_IDENTITY")
  fi

  if [[ $SSH_DEFAULT_PORT != 22 ]]; then
    args+=(-p "$SSH_DEFAULT_PORT")
  fi

  if [[ -n $SSH_DEFAULT_USER && $# -gt 0 ]]; then
    first="$1"

    if [[ $first != -* &&
          $first != *@* &&
          $first != *:* ]]; then
      set -- "${SSH_DEFAULT_USER}@${first}" "${@:2}"
    fi
  fi

  command ssh "${args[@]}" "$@"
}

# --- Connection aliases ------------------------------------------------------

alias sshv='ssh -v'
alias sshvv='ssh -vvv'
alias sshT='ssh -o RequestTTY=force'
alias sshN='ssh -N'
alias sshf='ssh -f'

# --- Public key distribution -------------------------------------------------

ssh-copy-id-default() {
  local key="${1:-${HOME}/.ssh/id_ed25519.pub}"

  if [[ $# -gt 0 ]]; then
    shift
  fi

  [[ -f $key ]] || key="${HOME}/.ssh/id_rsa.pub"

  if [[ ! -f $key ]]; then
    printf >&2 'ssh-copy-id-default: no public key found in ~/.ssh/\n'
    return 1
  fi

  if ! command -v ssh-copy-id >/dev/null 2>&1; then
    printf >&2 'ssh-copy-id-default: ssh-copy-id is unavailable\n'
    return 127
  fi

  if [[ $# -lt 1 ]]; then
    printf >&2 'usage: sshkey [public_key] <host>\n'
    return 2
  fi

  command ssh-copy-id -i "$key" "$@"
}

alias sshkey='ssh-copy-id-default'

# --- Remote command helpers --------------------------------------------------

sshrun() {
  if [[ $# -lt 2 ]]; then
    printf >&2 'usage: sshrun <host> <command...>\n'
    return 2
  fi

  local host="$1"
  shift

  ssh "$host" "$@"
}

sshroot() {
  if [[ $# -lt 1 ]]; then
    printf >&2 'usage: sshroot <host>\n'
    return 2
  fi

  ssh -t "$1" 'sudo -i'
}

# --- Tunnelling helpers ------------------------------------------------------

# Local forwarding:
# sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]

sshl() {
  if [[ $# -lt 4 ]]; then
    printf >&2 \
      'usage: sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]\n'
    return 2
  fi

  local lport="$1"
  local rhost="$2"
  local rport="$3"
  local target="$4"

  shift 4

  ssh -N -L "${lport}:${rhost}:${rport}" "$@" "$target"
}

# Remote forwarding:
# sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]

sshr() {
  if [[ $# -lt 4 ]]; then
    printf >&2 \
      'usage: sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]\n'
    return 2
  fi

  local rport="$1"
  local lhost="$2"
  local lport="$3"
  local target="$4"

  shift 4

  ssh -N -R "${rport}:${lhost}:${lport}" "$@" "$target"
}

# Dynamic SOCKS forwarding:
# sshs <local_port> <ssh_target> [ssh args...]

sshs() {
  if [[ $# -lt 2 ]]; then
    printf >&2 'usage: sshs <local_port> <ssh_target> [ssh args...]\n'
    return 2
  fi

  local lport="$1"
  local target="$2"

  shift 2

  printf 'SOCKS5 proxy on 127.0.0.1:%s via %s (Ctrl-C to stop)\n' \
    "$lport" "$target"

  ssh -N -D "$lport" "$@" "$target"
}

# --- Connection checks -------------------------------------------------------

# Quick reachability and authentication check.
# Reports elapsed time with one-second resolution for portability.

sshping() {
  if [[ $# -lt 1 ]]; then
    printf >&2 'usage: sshping <host> [ssh args...]\n'
    return 2
  fi

  local host="$1"
  local start end rc

  shift

  start=$SECONDS

  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$@" "$host" true \
    2>/dev/null; then
    rc=0
  else
    rc=$?
  fi

  end=$((SECONDS - start))

  if (( rc == 0 )); then
    printf 'OK    %s  (%s seconds)\n' "$host" "$end"
  else
    printf 'FAIL  %s  (ssh exit %d)\n' "$host" "$rc"
  fi

  return "$rc"
}

# --- Agent and key management -----------------------------------------------

# Start ssh-agent only when explicitly requested.

ssh-agent-start() {
  local agent_output

  if [[ -n ${SSH_AUTH_SOCK-} ]]; then
    printf 'ssh-agent already running: %s\n' "$SSH_AUTH_SOCK"
    return 0
  fi

  if ! command -v ssh-agent >/dev/null 2>&1; then
    printf >&2 'ssh-agent-start: ssh-agent is unavailable\n'
    return 127
  fi

  if ! agent_output=$(command ssh-agent -s); then
    printf >&2 'ssh-agent-start: failed to start ssh-agent\n'
    return 1
  fi

  eval "$agent_output" >/dev/null

  printf 'ssh-agent started: %s\n' "$SSH_AUTH_SOCK"
}

alias sshagent='ssh-agent-start'

# Add the default identity to the running agent.

ssh-add-default() {
  local key="${1:-${HOME}/.ssh/id_ed25519}"

  [[ -f $key ]] || key="${HOME}/.ssh/id_rsa"

  if [[ ! -f $key ]]; then
    printf >&2 'ssh-add-default: no identity found in ~/.ssh/\n'
    return 1
  fi

  if ! command -v ssh-add >/dev/null 2>&1; then
    printf >&2 'ssh-add-default: ssh-add is unavailable\n'
    return 127
  fi

  command ssh-add "$key"
}

alias sshadd='ssh-add-default'

# List fingerprints of identities loaded in the agent.

sshlist() {
  if ! command -v ssh-add >/dev/null 2>&1; then
    printf >&2 'sshlist: ssh-add is unavailable\n'
    return 127
  fi

  command ssh-add -l
}

# --- Configuration helpers ---------------------------------------------------

# List configured host patterns from SSH configuration.

sshhosts() {
  local cfg="${1:-${HOME}/.ssh/config}"

  if [[ ! -f $cfg ]]; then
    printf >&2 'sshhosts: %s not found\n' "$cfg"
    return 1
  fi

  awk '
    tolower($1) == "host" {
      for (i = 2; i <= NF; i++) {
        if ($i !~ /^[*!?]/) {
          print $i
        }
      }
    }
  ' "$cfg" | sort -u
}

# Print the effective SSH configuration for a host.

sshshow() {
  if [[ $# -lt 1 ]]; then
    printf >&2 'usage: sshshow <host>\n'
    return 2
  fi

  command ssh -G "$1" | sort
}

# --- Bash completion ---------------------------------------------------------

_ssh_aliases_hosts() {
  local cur="${COMP_WORDS[COMP_CWORD]}"

  COMPREPLY=()

  # shellcheck disable=SC2207
  COMPREPLY=(
    $(compgen -W "$(sshhosts 2>/dev/null)" -- "$cur")
  )
}

if [[ -n ${BASH_VERSION-} ]] && declare -F complete >/dev/null 2>&1; then
  complete -F _ssh_aliases_hosts sshrun sshroot sshping
fi

# --- SCP helpers -------------------------------------------------------------

# Fetch a remote file:
# sshget <host:path> <local_path>

sshget() {
  if [[ $# -lt 2 ]]; then
    printf >&2 'usage: sshget <host:path> <local_path>\n'
    return 2
  fi

  command scp -o "ServerAliveInterval=30" "$@"
}

# Transfer a local file to a remote destination using scp argument ordering.
alias sshput='sshget'

# --- Cleanup -----------------------------------------------------------------

unset agent_output
