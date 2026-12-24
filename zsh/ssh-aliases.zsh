# HETFS Shell Config — SSH aliases and helpers.
# SPDX-License-Identifier: MIT
#
# SSH convenience aliases and helper functions.
#
# Requirements:
#   - Zsh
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

# ---------------------------------------------------------------------------
# SSH availability
# ---------------------------------------------------------------------------

(( $+commands[ssh] )) || return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

(( ${+_HETFS_SSH_ALIASES_LOADED} )) && return 0

# ---------------------------------------------------------------------------
# Configuration defaults
# ---------------------------------------------------------------------------

: "${SSH_DEFAULT_USER:=}"
: "${SSH_DEFAULT_IDENTITY:=}"
: "${SSH_DEFAULT_PORT:=22}"

# SSH_COMMON_OPTS must be an indexed array.
# Preserve valid user-provided arrays and reject scalars or associative arrays.

if (( ${+parameters[SSH_COMMON_OPTS]} )); then
  if [[ ${(t)SSH_COMMON_OPTS} != *array* ]]; then
    print -u2 -- \
      'HETFS SSH: SSH_COMMON_OPTS must be an indexed array; using defaults.'
    unset SSH_COMMON_OPTS
  fi
fi

if (( ! ${+parameters[SSH_COMMON_OPTS]} )); then
  typeset -ga SSH_COMMON_OPTS=(
    -o 'ServerAliveInterval=30'
    -o 'ServerAliveCountMax=3'
    -o 'AddKeysToAgent=yes'
    -o 'Compression=yes'
  )
fi

# ---------------------------------------------------------------------------
# Configuration precedence
# ---------------------------------------------------------------------------
#
# user (default):
#   Preserve existing user aliases and functions.
#
# hetfs:
#   HETFS definitions take precedence over conflicting aliases and functions.
#
# Invalid values:
#   Warn and fall back to user precedence.
#
# External executables do not participate in ownership decisions.

() {
  local precedence="${HETFS_CONFIG_PRECEDENCE:-user}"

  case "$precedence" in
    user|hetfs)
      ;;
    *)
      print -u2 -- \
        "HETFS Zsh: invalid HETFS_CONFIG_PRECEDENCE '${precedence}'; using 'user'."
      precedence=user
      ;;
  esac

  # -------------------------------------------------------------------------
  # Temporary ownership helpers
  # -------------------------------------------------------------------------

  _hetfs_zsh_can_define() {
    local name="$1"

    if [[ "$precedence" == hetfs ]]; then
      if (( ${+aliases[$name]} )); then
        unalias "$name"
      fi

      if (( ${+functions[$name]} )); then
        unfunction "$name"
      fi

      return 0
    fi

    (( ! ${+aliases[$name]} && ! ${+functions[$name]} ))
  }

  _hetfs_zsh_define_alias() {
    local name="$1"
    local definition="$2"

    if _hetfs_zsh_can_define "$name"; then
      alias "${name}=${definition}"
    fi
  }

  # -------------------------------------------------------------------------
  # SSH command wrapper
  # -------------------------------------------------------------------------
  #
  # Explicit command-line options precede injected defaults because OpenSSH
  # generally uses the first obtained value for configuration options.
  #
  # Unknown options are forwarded unchanged without injecting defaults.
  # This avoids guessing whether an unfamiliar option consumes another
  # argument.

  if _hetfs_zsh_can_define ssh; then
    ssh() {
      local -a user_args ssh_args
      local arg option value option_key
      local destination=""
      local insert_index
      local argument_count
      local index=1
      local offset
      local option_length
      local needs_argument
      local inject_defaults=1

      local has_identity=0
      local has_port=0
      local has_user=0

      user_args=("$@")
      argument_count=${#user_args[@]}
      insert_index=$(( argument_count + 1 ))

      while (( index <= argument_count )); do
        arg="${user_args[$index]}"

        case "$arg" in
          --)
            insert_index=$index

            if (( index < argument_count )); then
              destination="${user_args[$(( index + 1 ))]}"
            fi

            break
            ;;

          -)
            destination="$arg"
            insert_index=$index
            break
            ;;

          -*)
            option_length=${#arg}
            offset=2

            while (( offset <= option_length )); do
              option="${arg[$offset]}"
              needs_argument=0

              case "$option" in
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
                value="${arg[$(( offset + 1 )),-1]}"

                # Support separate and attached argument forms.
                if [[ -z "$value" ]]; then
                  if (( index >= argument_count )); then
                    print -u2 -- \
                      "HETFS SSH: option -${option} requires an argument."
                    return 2
                  fi

                  value="${user_args[$(( index + 1 ))]}"
                  (( index++ ))
                fi

                case "$option" in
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
                    option_key="${value##[[:space:]]#}"
                    option_key="${option_key%%[[:space:]=]*}"
                    option_key="${option_key:l}"

                    case "$option_key" in
                      identityfile) has_identity=1 ;;
                      port) has_port=1 ;;
                      user) has_user=1 ;;
                    esac
                    ;;
                esac

                # An argument-taking option consumes the remainder of
                # its token. Do not interpret it as additional options.
                break
              fi

              (( offset++ ))
            done

            if (( ! inject_defaults )); then
              break
            fi
            ;;

          *)
            destination="$arg"
            insert_index=$index
            break
            ;;
        esac

        (( index++ ))
      done

      # Do not guess how unknown options consume arguments.
      if (( ! inject_defaults )); then
        command ssh "${user_args[@]}"
        return $?
      fi

      ssh_args=()

      # Preserve explicit options before the destination.
      for (( index = 1; index < insert_index; index++ )); do
        ssh_args+=("${user_args[$index]}")
      done

      # Apply the configured identity only when none was specified.
      if [[ -n "$SSH_DEFAULT_IDENTITY" ]] && (( ! has_identity )); then
        ssh_args+=(-i "$SSH_DEFAULT_IDENTITY")
      fi

      # Apply the configured port only when none was specified.
      if [[ -n "$SSH_DEFAULT_PORT" && "$SSH_DEFAULT_PORT" != 22 ]] \
        && (( ! has_port )); then
        ssh_args+=(-p "$SSH_DEFAULT_PORT")
      fi

      # Apply the configured username when the destination has no user.
      if [[ -n "$SSH_DEFAULT_USER" ]] \
        && (( ! has_user )) \
        && [[ -n "$destination" && "$destination" != -* \
          && "$destination" != *@* ]]; then
        ssh_args+=(-l "$SSH_DEFAULT_USER")
      fi

      # Common options follow individual defaults.
      ssh_args+=("${SSH_COMMON_OPTS[@]}")

      # Preserve the destination, terminator, and remote command arguments.
      for (( index = insert_index; index <= argument_count; index++ )); do
        ssh_args+=("${user_args[$index]}")
      done

      command ssh "${ssh_args[@]}"
    }
  fi

  # -------------------------------------------------------------------------
  # Connection aliases
  # -------------------------------------------------------------------------

  _hetfs_zsh_define_alias sshv 'ssh -v'
  _hetfs_zsh_define_alias sshvv 'ssh -vvv'
  _hetfs_zsh_define_alias sshT 'ssh -t'
  _hetfs_zsh_define_alias sshN 'ssh -N'
  _hetfs_zsh_define_alias sshf 'ssh -f'

  # -------------------------------------------------------------------------
  # Public key distribution
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define ssh-copy-id-default; then
    ssh-copy-id-default() {
      local key="$HOME/.ssh/id_ed25519.pub"
      local arg
      local explicit_identity=0

      # Support a public-key path as the first positional argument.
      if (( $# > 0 )) && [[ -f "$1" ]]; then
        key="$1"
        shift
      fi

      # Respect an explicit ssh-copy-id identity option.
      for arg in "$@"; do
        case "$arg" in
          -i|-i?*)
            explicit_identity=1
            break
            ;;
        esac
      done

      if (( ! explicit_identity )); then
        if [[ ! -f "$key" && -z "$SSH_DEFAULT_IDENTITY" ]]; then
          key="$HOME/.ssh/id_rsa.pub"
        elif [[ ! -f "$key" && -n "$SSH_DEFAULT_IDENTITY" ]]; then
          key="${SSH_DEFAULT_IDENTITY}.pub"
        fi

        if [[ ! -f "$key" ]]; then
          print -u2 -- 'ssh-copy-id-default: no public key found'
          return 1
        fi
      fi

      if (( ! $+commands[ssh-copy-id] )); then
        print -u2 -- 'ssh-copy-id-default: ssh-copy-id is unavailable'
        return 127
      fi

      if (( $# < 1 )); then
        print -u2 -- \
          'Usage: sshkey [public_key] <host> [ssh-copy-id options...]'
        return 2
      fi

      if (( explicit_identity )); then
        command ssh-copy-id "$@"
      else
        command ssh-copy-id -i "$key" "$@"
      fi
    }
  fi

  _hetfs_zsh_define_alias sshkey 'ssh-copy-id-default'

  # -------------------------------------------------------------------------
  # Remote command helpers
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshrun; then
    sshrun() {
      if (( $# < 2 )); then
        print -u2 -- 'Usage: sshrun <host> <command...>'
        return 2
      fi

      local host="$1"
      shift

      \ssh "$host" "$@"
    }
  fi

  if _hetfs_zsh_can_define sshroot; then
    sshroot() {
      if (( $# != 1 )); then
        print -u2 -- 'Usage: sshroot <host>'
        return 2
      fi

      \ssh -t "$1" 'sudo -i'
    }
  fi

  # -------------------------------------------------------------------------
  # Tunnelling helpers
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshl; then
    sshl() {
      if (( $# < 4 )); then
        print -u2 -- \
          'Usage: sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]'
        return 2
      fi

      local local_port="$1"
      local remote_host="$2"
      local remote_port="$3"
      local target="$4"

      shift 4

      \ssh -N -L "${local_port}:${remote_host}:${remote_port}" "$@" "$target"
    }
  fi

  if _hetfs_zsh_can_define sshr; then
    sshr() {
      if (( $# < 4 )); then
        print -u2 -- \
          'Usage: sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]'
        return 2
      fi

      local remote_port="$1"
      local local_host="$2"
      local local_port="$3"
      local target="$4"

      shift 4

      \ssh -N -R "${remote_port}:${local_host}:${local_port}" "$@" "$target"
    }
  fi

  if _hetfs_zsh_can_define sshs; then
    sshs() {
      if (( $# < 2 )); then
        print -u2 -- 'Usage: sshs <local_port> <ssh_target> [ssh args...]'
        return 2
      fi

      local local_port="$1"
      local target="$2"

      shift 2

      print -- \
        "SOCKS5 proxy on 127.0.0.1:${local_port} via ${target} (Ctrl-C to stop)"

      \ssh -N -D "$local_port" "$@" "$target"
    }
  fi

  # -------------------------------------------------------------------------
  # Connection checks
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshping; then
    sshping() {
      if (( $# < 1 )); then
        print -u2 -- 'Usage: sshping <host> [ssh options...]'
        return 2
      fi

      local host="$1"
      local start_time=$SECONDS
      local elapsed
      local status

      shift

      if \ssh -o BatchMode=yes -o ConnectTimeout=5 "$@" "$host" true \
        2>/dev/null; then
        status=0
      else
        status=$?
      fi

      elapsed=$(( SECONDS - start_time ))

      if (( status == 0 )); then
        printf 'OK    %s (%s seconds)\n' "$host" "$elapsed"
      else
        printf 'FAIL  %s (ssh exit %d)\n' "$host" "$status"
      fi

      return "$status"
    }
  fi

  # -------------------------------------------------------------------------
  # Configuration inspection
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshshow; then
    sshshow() {
      if (( $# != 1 )); then
        print -u2 -- 'Usage: sshshow <host>'
        return 2
      fi

      \ssh -G "$1" | command sort
    }
  fi

  # -------------------------------------------------------------------------
  # Agent and key management
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define ssh-agent-start; then
    ssh-agent-start() {
      local agent_status
      local agent_output

      if [[ -n "${SSH_AUTH_SOCK-}" ]] && (( $+commands[ssh-add] )); then
        command ssh-add -l >/dev/null 2>&1
        agent_status=$?

        if (( agent_status <= 1 )); then
          print -- "SSH agent already running: ${SSH_AUTH_SOCK}"
          return 0
        fi
      fi

      if (( ! $+commands[ssh-agent] )); then
        print -u2 -- 'ssh-agent-start: ssh-agent is unavailable'
        return 127
      fi

      if ! agent_output="$(command ssh-agent -s)"; then
        print -u2 -- 'ssh-agent-start: failed to start ssh-agent'
        return 1
      fi

      if ! eval "$agent_output" >/dev/null; then
        print -u2 -- 'ssh-agent-start: failed to initialize agent environment'
        return 1
      fi

      if [[ -z "${SSH_AUTH_SOCK-}" ]]; then
        print -u2 -- 'ssh-agent-start: SSH_AUTH_SOCK was not initialized'
        return 1
      fi

      print -- "SSH agent started: ${SSH_AUTH_SOCK}"
    }
  fi

  _hetfs_zsh_define_alias sshagent 'ssh-agent-start'

  if _hetfs_zsh_can_define ssh-add-default; then
    ssh-add-default() {
      local key=""

      if (( $# > 1 )); then
        print -u2 -- 'Usage: sshadd [private_key]'
        return 2
      fi

      if (( ! $+commands[ssh-add] )); then
        print -u2 -- 'ssh-add-default: ssh-add is unavailable'
        return 127
      fi

      if (( $# == 1 )); then
        key="$1"

        if [[ ! -f "$key" ]]; then
          print -u2 -- "ssh-add-default: identity not found: ${key}"
          return 1
        fi
      elif [[ -n "$SSH_DEFAULT_IDENTITY" ]]; then
        key="$SSH_DEFAULT_IDENTITY"

        if [[ ! -f "$key" ]]; then
          print -u2 -- \
            "ssh-add-default: configured identity not found: ${key}"
          return 1
        fi
      elif [[ -f "$HOME/.ssh/id_ed25519" ]]; then
        key="$HOME/.ssh/id_ed25519"
      elif [[ -f "$HOME/.ssh/id_rsa" ]]; then
        key="$HOME/.ssh/id_rsa"
      else
        print -u2 -- 'ssh-add-default: no identity found in ~/.ssh/'
        return 1
      fi

      command ssh-add "$key"
    }
  fi

  _hetfs_zsh_define_alias sshadd 'ssh-add-default'

  if _hetfs_zsh_can_define sshlist; then
    sshlist() {
      if (( ! $+commands[ssh-add] )); then
        print -u2 -- 'sshlist: ssh-add is unavailable'
        return 127
      fi

      command ssh-add -l
    }
  fi

  # -------------------------------------------------------------------------
  # SSH configuration helpers
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshhosts; then
    sshhosts() {
      local config_file="${1:-$HOME/.ssh/config}"

      if [[ ! -r "$config_file" ]]; then
        print -u2 -- "sshhosts: cannot read ${config_file}"
        return 1
      fi

      command awk '
        tolower($1) == "host" {
          for (i = 2; i <= NF; i++) {
            if ($i !~ /[*?!]/) {
              print $i
            }
          }
        }
      ' "$config_file" | command sort -u
    }
  fi

  # -------------------------------------------------------------------------
  # SCP helpers
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define sshget; then
    sshget() {
      if (( ! $+commands[scp] )); then
        print -u2 -- 'sshget: scp is unavailable'
        return 127
      fi

      command scp -o 'ServerAliveInterval=30' "$@"
    }
  fi

  _hetfs_zsh_define_alias sshput 'sshget'

  # -------------------------------------------------------------------------
  # Zsh completion
  # -------------------------------------------------------------------------

  if _hetfs_zsh_can_define _ssh_aliases_hosts; then
    _ssh_aliases_hosts() {
      local -a hosts

      hosts=("${(@f)$(sshhosts)}")

      if (( ${#hosts[@]} )); then
        compadd -- "${hosts[@]}"
      fi
    }
  fi

  if (( $+functions[compdef] && $+functions[_ssh_aliases_hosts] )); then
    local completion_target

    for completion_target in sshrun sshroot sshping sshshow; do
      if (( ${+functions[$completion_target]} )); then
        compdef _ssh_aliases_hosts "$completion_target"
      fi
    done
  fi

  # -------------------------------------------------------------------------
  # Cleanup and completion marker
  # -------------------------------------------------------------------------

  unfunction _hetfs_zsh_define_alias 2>/dev/null
  unfunction _hetfs_zsh_can_define 2>/dev/null

  typeset -g _HETFS_SSH_ALIASES_LOADED=1
}
