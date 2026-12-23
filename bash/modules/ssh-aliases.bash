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
#   - scp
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
#   - Modify SSH configuration or known_hosts.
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

# SSH_COMMON_OPTS must be an array when defined by the user.
if ! declare -p SSH_COMMON_OPTS 2>/dev/null | grep -q '^declare -a'; then
  SSH_COMMON_OPTS=(
    -o "ServerAliveInterval=30"
    -o "ServerAliveCountMax=3"
    -o "AddKeysToAgent=yes"
    -o "Compression=yes"
  )
fi

# --- SSH command wrapper -----------------------------------------------------

# Apply configured defaults without consuming or modifying the caller's
# original arguments.
#
# Explicit command-line options are placed before common options so that
# OpenSSH's first-obtained-value behavior preserves explicit user settings.
#
# The parser supports:
#   - Separate and attached forms of -i, -l, -p and -o.
#   - Options that consume an additional argument.
#   - Options before the destination.
#   - The -- option terminator.
#
# SSH_DEFAULT_USER is applied only to a plain host destination. It is not
# applied to user@host, host:path, or option-only invocations.

ssh() {
  local -a user_args
  local -a ssh_args
  local -a options_with_arguments=(
    -B -b -c -D -E -e -F -I -i -J -L
    -l -m -O -o -p -P -R -S -W -w
  )

  local arg
  local value
  local option_key
  local destination=""
  local destination_index=-1
  local index=0
  local argument_count

  local has_identity=0
  local has_port=0
  local has_user=0

  user_args=("$@")
  argument_count=${#user_args[@]}

  while (( index < argument_count )); do
    arg="${user_args[index]}"

    case "$arg" in
      --)
        index=$((index + 1))

        if (( index < argument_count )); then
          destination="${user_args[index]}"
          destination_index=$index
        fi

        break
        ;;

      -i|-l|-p|-o)
        option_key="$arg"
        index=$((index + 1))
        value="${user_args[index]-}"

        case "$option_key" in
          -i)
            has_identity=1
            ;;
          -l)
            has_user=1
            ;;
          -p)
            has_port=1
            ;;
          -o)
            option_key="${value%%=*}"
            option_key="${option_key,,}"

            case "$option_key" in
              identityfile)
                has_identity=1
                ;;
              port)
                has_port=1
                ;;
              user)
                has_user=1
                ;;
            esac
            ;;
        esac

        index=$((index + 1))
        continue
        ;;

      -i?*)
        has_identity=1
        ;;

      -l?*)
        has_user=1
        ;;

      -p?*)
        has_port=1
        ;;

      -o?*)
        value="${arg#-o}"
        option_key="${value%%=*}"
        option_key="${option_key,,}"

        case "$option_key" in
          identityfile)
            has_identity=1
            ;;
          port)
            has_port=1
            ;;
          user)
            has_user=1
            ;;
        esac
        ;;

      -*)
        if [[ " ${options_with_arguments[*]} " == *" $arg "* ]]; then
          index=$((index + 2))
        else
          index=$((index + 1))
        fi

        continue
        ;;

      *)
        destination="$arg"
        destination_index=$index
        break
        ;;
    esac

    index=$((index + 1))
  done

  # Keep the original command-line options first. OpenSSH generally uses
  # the first obtained value for a configuration keyword.
  ssh_args=()

  if (( destination_index >= 0 )); then
    ssh_args+=("${user_args[@]:0:destination_index}")
  else
    ssh_args=("${user_args[@]}")
  fi

  # Apply the configured identity only when the caller did not specify one.
  if [[ -n $SSH_DEFAULT_IDENTITY ]] && (( ! has_identity )); then
    ssh_args+=(-i "$SSH_DEFAULT_IDENTITY")
  fi

  # Apply the configured port only when the caller did not specify one.
  if [[ -n $SSH_DEFAULT_PORT && $SSH_DEFAULT_PORT != 22 ]] \
    && (( ! has_port )); then
    ssh_args+=(-p "$SSH_DEFAULT_PORT")
  fi

  # Apply the configured username only to a plain host destination.
  if [[ -n $SSH_DEFAULT_USER ]] \
    && (( ! has_user )) \
    && [[ -n $destination ]] \
    && [[ $destination != -* ]] \
    && [[ $destination != *@* ]] \
    && [[ $destination != *:* ]]; then
    ssh_args+=(-l "$SSH_DEFAULT_USER")
  fi

  # Common options follow explicit command-line options. They are inserted
  # before the destination so they cannot become part of the remote command.
  if (( destination_index >= 0 )); then
    ssh_args+=("${SSH_COMMON_OPTS[@]}")
    ssh_args+=("${user_args[@]:destination_index}")
  else
    ssh_args+=("${SSH_COMMON_OPTS[@]}")
  fi

  command ssh "${ssh_args[@]}"
}

# --- Connection aliases ------------------------------------------------------

alias sshv='ssh -v'
alias sshvv='ssh -vvv'
alias sshT='ssh -t'
alias sshN='ssh -N'
alias sshf='ssh -f'

# --- Public key distribution -------------------------------------------------

ssh-copy-id-default() {
  local key="${1:-${HOME}/.ssh/id_ed25519.pub}"

  if [[ $# -gt 0 && -f $1 ]]; then
    key="$1"
    shift
  elif [[ $# -gt 0 ]]; then
    key="${HOME}/.ssh/id_ed25519.pub"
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
    printf >&2 'usage: sshkey [public_key] <host> [ssh-copy-id options...]\n'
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
  if [[ $# -ne 1 ]]; then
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

  local local_port="$1"
  local remote_host="$2"
  local remote_port="$3"
  local target="$4"

  shift 4

  ssh -N -L "${local_port}:${remote_host}:${remote_port}" "$@" "$target"
}

# Remote forwarding:
# sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]

sshr() {
  if [[ $# -lt 4 ]]; then
    printf >&2 \
      'usage: sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]\n'
    return 2
  fi

  local remote_port="$1"
  local local_host="$2"
  local local_port="$3"
  local target="$4"

  shift 4

  ssh -N -R "${remote_port}:${local_host}:${local_port}" "$@" "$target"
}

# Dynamic SOCKS forwarding:
# sshs <local_port> <ssh_target> [ssh args...]

sshs() {
  if [[ $# -lt 2 ]]; then
    printf >&2 'usage: sshs <local_port> <ssh_target> [ssh args...]\n'
    return 2
  fi

  local local_port="$1"
  local target="$2"

  shift 2

  printf 'SOCKS5 proxy on 127.0.0.1:%s via %s (Ctrl-C to stop)\n' \
    "$local_port" "$target"

  ssh -N -D "$local_port" "$@" "$target"
}

# --- Connection checks -------------------------------------------------------

sshping() {
  if [[ $# -lt 1 ]]; then
    printf >&2 'usage: sshping <host> [ssh options...]\n'
    return 2
  fi

  local host="$1"
  local start
  local elapsed
  local rc

  shift

  start=$SECONDS

  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$@" "$host" true \
    2>/dev/null; then
    rc=0
  else
    rc=$?
  fi

  elapsed=$((SECONDS - start))

  if (( rc == 0 )); then
    printf 'OK    %s  (%s seconds)\n' "$host" "$elapsed"
  else
    printf 'FAIL  %s  (ssh exit %d)\n' "$host" "$rc"
  fi

  return "$rc"
}

# --- Agent and key management -----------------------------------------------

ssh-agent-start() {
  local agent_output
  local agent_status

  if [[ -n ${SSH_AUTH_SOCK-} ]] \
    && command -v ssh-add >/dev/null 2>&1; then
    command ssh-add -l >/dev/null 2>&1
    agent_status=$?

    if (( agent_status <= 1 )); then
      printf 'ssh-agent already running: %s\n' "$SSH_AUTH_SOCK"
      return 0
    fi
  fi

  if ! command -v ssh-agent >/dev/null 2>&1; then
    printf >&2 'ssh-agent-start: ssh-agent is unavailable\n'
    return 127
  fi

  if ! agent_output=$(command ssh-agent -s); then
    printf >&2 'ssh-agent-start: failed to start ssh-agent\n'
    return 1
  fi

  if ! eval "$agent_output" >/dev/null; then
    printf >&2 'ssh-agent-start: failed to initialize agent environment\n'
    return 1
  fi

  if [[ -z ${SSH_AUTH_SOCK-} ]]; then
    printf >&2 'ssh-agent-start: SSH_AUTH_SOCK was not initialized\n'
    return 1
  fi

  printf 'ssh-agent started: %s\n' "$SSH_AUTH_SOCK"
}

alias sshagent='ssh-agent-start'

ssh-add-default() {
  local key="${1:-${SSH_DEFAULT_IDENTITY:-${HOME}/.ssh/id_ed25519}}"

  [[ -f $key ]] || key="${HOME}/.ssh/id_ed25519"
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

sshlist() {
  if ! command -v ssh-add >/dev/null 2>&1; then
    printf >&2 'sshlist: ssh-add is unavailable\n'
    return 127
  fi

  command ssh-add -l
}

# --- Configuration helpers ---------------------------------------------------

sshhosts() {
  local config_file="${1:-${HOME}/.ssh/config}"

  if [[ ! -f $config_file ]]; then
    printf >&2 'sshhosts: %s not found\n' "$config_file"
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
  ' "$config_file" | sort -u
}

sshshow() {
  if [[ $# -ne 1 ]]; then
    printf >&2 'usage: sshshow <host>\n'
    return 2
  fi

  command ssh -G "$1" | sort
}

# --- Bash completion ---------------------------------------------------------

_ssh_aliases_hosts() {
  local current="${COMP_WORDS[COMP_CWORD]}"

  COMPREPLY=()

  # shellcheck disable=SC2207
  COMPREPLY=(
    $(compgen -W "$(sshhosts 2>/dev/null)" -- "$current")
  )
}

if declare -F complete >/dev/null 2>&1; then
  complete -F _ssh_aliases_hosts sshrun sshroot sshping
fi

# --- SCP helpers -------------------------------------------------------------

# Generic SCP transfer helper.
#
# Download:
#   sshget <host:path> <local_path>
#
# Upload:
#   sshput <local_path> <host:path>

sshget() {
  if ! command -v scp >/dev/null 2>&1; then
    printf >&2 'sshget: scp is unavailable\n'
    return 127
  fi

  command scp -o "ServerAliveInterval=30" "$@"
}

alias sshput='sshget'
