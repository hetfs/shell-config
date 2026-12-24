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
# This module does not install software, generate or modify keys,
# modify SSH configuration, start an agent automatically, or
# establish network connections during startup.
# =============================================================================

# --- SSH availability --------------------------------------------------------

type -P ssh >/dev/null 2>&1 || return 0

# --- Idempotency -------------------------------------------------------------

[[ -n ${__HETFS_SSH_ALIASES_LOADED-} ]] && return 0

# --- Configuration defaults --------------------------------------------------

: "${SSH_DEFAULT_USER:=}"
: "${SSH_DEFAULT_IDENTITY:=}"
: "${SSH_DEFAULT_PORT:=22}"

# SSH_COMMON_OPTS must be an indexed array when supplied by the user.
# Accept exported indexed arrays (declare -ax), but reject associative arrays.

__hetfs_ssh_common_opts_declaration=

if declare -p SSH_COMMON_OPTS &>/dev/null; then
  __hetfs_ssh_common_opts_declaration=$(declare -p SSH_COMMON_OPTS)

  if [[ ! $__hetfs_ssh_common_opts_declaration =~ ^declare\ -[^[:space:]]*a[^[:space:]]*\ SSH_COMMON_OPTS= ]]; then
    printf >&2 \
      'HETFS SSH: SSH_COMMON_OPTS must be an indexed array; using defaults.\n'

    unset SSH_COMMON_OPTS
  fi
fi

if ! declare -p SSH_COMMON_OPTS &>/dev/null; then
  SSH_COMMON_OPTS=(
    -o "ServerAliveInterval=30"
    -o "ServerAliveCountMax=3"
    -o "AddKeysToAgent=yes"
    -o "Compression=yes"
  )
fi

unset __hetfs_ssh_common_opts_declaration

# --- SSH command wrapper -----------------------------------------------------

# Inject configured defaults before the destination.
#
# OpenSSH generally uses the first obtained value for configuration options.
# Explicit command-line options are therefore retained before injected
# defaults. SSH_COMMON_OPTS follows the individual defaults.
#
# Unknown options are forwarded unchanged without injecting defaults. This
# avoids guessing whether an unfamiliar option consumes another argument.

if __hetfs_bash_can_define ssh; then
  ssh() {
    local -a user_args=("$@")
    local -a ssh_args=()

    local arg
    local option
    local value
    local option_key
    local destination=""
    local insert_index=${#user_args[@]}
    local argument_count=${#user_args[@]}
    local index=0
    local offset
    local option_length
    local needs_argument
    local inject_defaults=1

    local has_identity=0
    local has_port=0
    local has_user=0

    while (( index < argument_count )); do
      arg=${user_args[index]}

      case $arg in
        --)
          insert_index=$index

          if (( index + 1 < argument_count )); then
            destination=${user_args[index + 1]}
          fi

          break
          ;;

        -)
          destination=$arg
          insert_index=$index
          break
          ;;

        -*)
          option_length=${#arg}
          offset=1

          while (( offset < option_length )); do
            option=${arg:offset:1}
            needs_argument=0

            case $option in
              # OpenSSH options requiring an argument.
              B|b|c|D|E|e|F|I|i|J|L|l|m|O|o|P|p|Q|R|S|W|w)
                needs_argument=1
                ;;

              # Recognized options without an argument.
              4|6|A|a|C|f|G|g|K|k|M|N|n|q|s|T|t|V|v|X|x|Y)
                ;;

              *)
                inject_defaults=0
                break 2
                ;;
            esac

            if (( needs_argument )); then
              value=${arg:offset+1}

              # Support both separate and attached argument forms.
              if [[ -z $value ]]; then
                if (( index + 1 >= argument_count )); then
                  printf >&2 \
                    'HETFS SSH: option -%s requires an argument.\n' \
                    "$option"
                  return 2
                fi

                value=${user_args[index + 1]}
                index=$((index + 1))
              fi

              # Detect explicit identity, port, and username settings.
              case $option in
                i)
                  has_identity=1
                  ;;

                p)
                  has_port=1
                  ;;

                l)
                  has_user=1
                  ;;

                o)
                  # Accept IdentityFile=value and IdentityFile value forms.
                  option_key=${value#"${value%%[![:space:]]*}"}
                  option_key=${option_key%%[[:space:]=]*}
                  option_key=${option_key,,}

                  case $option_key in
                    identityfile) has_identity=1 ;;
                    port) has_port=1 ;;
                    user) has_user=1 ;;
                  esac
                  ;;
              esac

              # An argument-taking option consumes the rest of its token.
              # No further characters in that token are separate options.
              break
            fi

            offset=$((offset + 1))
          done

          if (( ! inject_defaults )); then
            break
          fi
          ;;

        *)
          destination=$arg
          insert_index=$index
          break
          ;;
      esac

      index=$((index + 1))
    done

    # Do not guess how unknown options consume arguments.
    if (( ! inject_defaults )); then
      command ssh "${user_args[@]}"
      return $?
    fi

    # Preserve explicit options before the destination.
    if (( insert_index > 0 )); then
      ssh_args+=("${user_args[@]:0:insert_index}")
    fi

    # Apply the configured identity only when none was specified.
    if [[ -n $SSH_DEFAULT_IDENTITY ]] && (( ! has_identity )); then
      ssh_args+=(-i "$SSH_DEFAULT_IDENTITY")
    fi

    # Apply the configured port only when none was specified.
    if [[ -n $SSH_DEFAULT_PORT && $SSH_DEFAULT_PORT != 22 ]] \
      && (( ! has_port )); then
      ssh_args+=(-p "$SSH_DEFAULT_PORT")
    fi

    # Apply the configured username when the destination has no user.
    if [[ -n $SSH_DEFAULT_USER ]] \
      && (( ! has_user )) \
      && [[ -n $destination && $destination != -* && $destination != *@* ]]; then
      ssh_args+=(-l "$SSH_DEFAULT_USER")
    fi

    # Common options follow individual defaults.
    ssh_args+=("${SSH_COMMON_OPTS[@]}")

    # Preserve destination, terminator, and remote command arguments.
    if (( insert_index < argument_count )); then
      ssh_args+=("${user_args[@]:insert_index}")
    fi

    command ssh "${ssh_args[@]}"
  }
fi

# --- Connection aliases ------------------------------------------------------

__hetfs_bash_define_alias sshv 'ssh -v'
__hetfs_bash_define_alias sshvv 'ssh -vvv'
__hetfs_bash_define_alias sshT 'ssh -t'
__hetfs_bash_define_alias sshN 'ssh -N'
__hetfs_bash_define_alias sshf 'ssh -f'

# --- Public key distribution -------------------------------------------------

if __hetfs_bash_can_define ssh-copy-id-default; then
  ssh-copy-id-default() {
    local key="${HOME}/.ssh/id_ed25519.pub"

    if [[ $# -gt 0 && -f $1 ]]; then
      key=$1
      shift
    fi

    if [[ ! -f $key && -z ${SSH_DEFAULT_IDENTITY-} ]]; then
      key="${HOME}/.ssh/id_rsa.pub"
    elif [[ ! -f $key && -n ${SSH_DEFAULT_IDENTITY-} ]]; then
      key="${SSH_DEFAULT_IDENTITY}.pub"
    fi

    if [[ ! -f $key ]]; then
      printf >&2 'ssh-copy-id-default: no public key found\n'
      return 1
    fi

    if ! type -P ssh-copy-id >/dev/null 2>&1; then
      printf >&2 'ssh-copy-id-default: ssh-copy-id is unavailable\n'
      return 127
    fi

    if [[ $# -lt 1 ]]; then
      printf >&2 \
        'usage: sshkey [public_key] <host> [ssh-copy-id options...]\n'
      return 2
    fi

    command ssh-copy-id -i "$key" "$@"
  }
fi

__hetfs_bash_define_alias sshkey 'ssh-copy-id-default'

# --- Remote command helpers -------------------------------------------------

if __hetfs_bash_can_define sshrun; then
  sshrun() {
    if [[ $# -lt 2 ]]; then
      printf >&2 'usage: sshrun <host> <command...>\n'
      return 2
    fi

    local host=$1
    shift

    ssh "$host" "$@"
  }
fi

if __hetfs_bash_can_define sshroot; then
  sshroot() {
    if [[ $# -ne 1 ]]; then
      printf >&2 'usage: sshroot <host>\n'
      return 2
    fi

    ssh -t "$1" 'sudo -i'
  }
fi

# --- Tunnelling helpers ------------------------------------------------------

if __hetfs_bash_can_define sshl; then
  sshl() {
    if [[ $# -lt 4 ]]; then
      printf >&2 \
        'usage: sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]\n'
      return 2
    fi

    local local_port=$1
    local remote_host=$2
    local remote_port=$3
    local target=$4

    shift 4

    ssh -N -L "${local_port}:${remote_host}:${remote_port}" "$@" "$target"
  }
fi

if __hetfs_bash_can_define sshr; then
  sshr() {
    if [[ $# -lt 4 ]]; then
      printf >&2 \
        'usage: sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]\n'
      return 2
    fi

    local remote_port=$1
    local local_host=$2
    local local_port=$3
    local target=$4

    shift 4

    ssh -N -R "${remote_port}:${local_host}:${local_port}" "$@" "$target"
  }
fi

if __hetfs_bash_can_define sshs; then
  sshs() {
    if [[ $# -lt 2 ]]; then
      printf >&2 'usage: sshs <local_port> <ssh_target> [ssh args...]\n'
      return 2
    fi

    local local_port=$1
    local target=$2

    shift 2

    printf 'SOCKS5 proxy on 127.0.0.1:%s via %s (Ctrl-C to stop)\n' \
      "$local_port" "$target"

    ssh -N -D "$local_port" "$@" "$target"
  }
fi

# --- Connection checks -------------------------------------------------------

if __hetfs_bash_can_define sshping; then
  sshping() {
    if [[ $# -lt 1 ]]; then
      printf >&2 'usage: sshping <host> [ssh options...]\n'
      return 2
    fi

    local host=$1
    local start
    local elapsed
    local status

    shift

    start=$SECONDS

    if ssh -o BatchMode=yes -o ConnectTimeout=5 "$@" "$host" true \
      2>/dev/null; then
      status=0
    else
      status=$?
    fi

    elapsed=$((SECONDS - start))

    if (( status == 0 )); then
      printf 'OK    %s (%s seconds)\n' "$host" "$elapsed"
    else
      printf 'FAIL  %s (ssh exit %d)\n' "$host" "$status"
    fi

    return "$status"
  }
fi

# --- Agent and key management -----------------------------------------------

if __hetfs_bash_can_define ssh-agent-start; then
  ssh-agent-start() {
    local agent_output
    local agent_status

    if [[ -n ${SSH_AUTH_SOCK-} ]] \
      && type -P ssh-add >/dev/null 2>&1; then
      command ssh-add -l >/dev/null 2>&1
      agent_status=$?

      if (( agent_status <= 1 )); then
        printf 'ssh-agent already running: %s\n' "$SSH_AUTH_SOCK"
        return 0
      fi
    fi

    if ! type -P ssh-agent >/dev/null 2>&1; then
      printf >&2 'ssh-agent-start: ssh-agent is unavailable\n'
      return 127
    fi

    if ! agent_output=$(command ssh-agent -s); then
      printf >&2 'ssh-agent-start: failed to start ssh-agent\n'
      return 1
    fi

    # ssh-agent -s returns shell assignments for the current process.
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
fi

__hetfs_bash_define_alias sshagent 'ssh-agent-start'

if __hetfs_bash_can_define ssh-add-default; then
  ssh-add-default() {
    local key=""

    if [[ $# -gt 1 ]]; then
      printf >&2 'usage: sshadd [private_key]\n'
      return 2
    fi

    if ! type -P ssh-add >/dev/null 2>&1; then
      printf >&2 'ssh-add-default: ssh-add is unavailable\n'
      return 127
    fi

    if [[ $# -eq 1 ]]; then
      key=$1

      if [[ ! -f $key ]]; then
        printf >&2 'ssh-add-default: identity not found: %s\n' "$key"
        return 1
      fi
    elif [[ -n $SSH_DEFAULT_IDENTITY ]]; then
      key=$SSH_DEFAULT_IDENTITY

      if [[ ! -f $key ]]; then
        printf >&2 \
          'ssh-add-default: configured identity not found: %s\n' "$key"
        return 1
      fi
    elif [[ -f ${HOME}/.ssh/id_ed25519 ]]; then
      key="${HOME}/.ssh/id_ed25519"
    elif [[ -f ${HOME}/.ssh/id_rsa ]]; then
      key="${HOME}/.ssh/id_rsa"
    else
      printf >&2 'ssh-add-default: no identity found in ~/.ssh/\n'
      return 1
    fi

    command ssh-add "$key"
  }
fi

__hetfs_bash_define_alias sshadd 'ssh-add-default'

if __hetfs_bash_can_define sshlist; then
  sshlist() {
    if ! type -P ssh-add >/dev/null 2>&1; then
      printf >&2 'sshlist: ssh-add is unavailable\n'
      return 127
    fi

    command ssh-add -l
  }
fi

# --- Configuration helpers --------------------------------------------------

if __hetfs_bash_can_define sshhosts; then
  # Public helper accepts an optional SSH configuration path.
  # shellcheck disable=SC2120
  sshhosts() {
    local config_file="${1:-${HOME}/.ssh/config}"

    if [[ ! -r $config_file ]]; then
      printf >&2 'sshhosts: cannot read %s\n' "$config_file"
      return 1
    fi

    awk '
      tolower($1) == "host" {
        for (i = 2; i <= NF; i++) {
          if ($i !~ /[*?!]/) {
            print $i
          }
        }
      }
    ' "$config_file" | sort -u
  }
fi

if __hetfs_bash_can_define sshshow; then
  sshshow() {
    if [[ $# -ne 1 ]]; then
      printf >&2 'usage: sshshow <host>\n'
      return 2
    fi

    ssh -G "$1" | sort
  }
fi

# --- Bash completion ---------------------------------------------------------

if __hetfs_bash_can_define _ssh_aliases_hosts; then
  _ssh_aliases_hosts() {
    local current=${COMP_WORDS[COMP_CWORD]}

    COMPREPLY=()

    # shellcheck disable=SC2207
    COMPREPLY=(
      $(compgen -W "$(sshhosts 2>/dev/null)" -- "$current")
    )
  }

  __HETFS_SSH_COMPLETION_DEFINED=1
fi

# `complete` is a Bash builtin, not a function.
if [[ -n ${__HETFS_SSH_COMPLETION_DEFINED-} ]] \
  && [[ $(type -t complete) == builtin ]]; then
  complete -F _ssh_aliases_hosts sshrun sshroot sshping
fi

# --- SCP helpers -------------------------------------------------------------

if __hetfs_bash_can_define sshget; then
  sshget() {
    if ! type -P scp >/dev/null 2>&1; then
      printf >&2 'sshget: scp is unavailable\n'
      return 127
    fi

    command scp -o "ServerAliveInterval=30" "$@"
  }
fi

__hetfs_bash_define_alias sshput 'sshget'

# --- Completion marker -------------------------------------------------------

__HETFS_SSH_ALIASES_LOADED=1
