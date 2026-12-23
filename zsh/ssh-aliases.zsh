# =============================================================================
# ssh-aliases.zsh
#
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
# Responsibilities:
#   - Provide configurable SSH defaults.
#   - Wrap the native SSH command.
#   - Provide connection and tunnelling helpers.
#   - Provide SSH agent and key-management helpers.
#   - Inspect SSH configuration and discover configured hosts.
#   - Provide Zsh host completion.
#
# This module does not:
#   - Install or update SSH software.
#   - Generate or modify SSH keys automatically.
#   - Modify SSH configuration or known_hosts.
#   - Start an SSH agent automatically.
#   - Establish network connections during startup.
# =============================================================================

# --- SSH availability --------------------------------------------------------

(( $+commands[ssh] )) || return 0

# --- Idempotency -------------------------------------------------------------

if (( ${+_HETFS_SSH_ALIASES_LOADED} )); then
    return 0
fi

typeset -g _HETFS_SSH_ALIASES_LOADED=1

# --- Configuration defaults --------------------------------------------------

: ${SSH_DEFAULT_USER:=}
: ${SSH_DEFAULT_IDENTITY:=}
: ${SSH_DEFAULT_PORT:=22}

# SSH_COMMON_OPTS must be an array when defined by the user.
if (( ! ${+SSH_COMMON_OPTS} )); then
    typeset -ga SSH_COMMON_OPTS=(
        -o ServerAliveInterval=30
        -o ServerAliveCountMax=3
        -o AddKeysToAgent=yes
        -o Compression=yes
    )
fi

# --- SSH command wrapper -----------------------------------------------------

# Apply defaults without overriding explicit command-line settings.
#
# The parser skips arguments consumed by OpenSSH options before identifying
# the destination. It supports separate and attached forms of -i, -l, -p,
# and -o, as well as other common options that consume arguments.
ssh() {
    local -a ssh_args user_args
    local arg value option_key destination=""
    local has_identity=0
    local has_port=0
    local has_user=0
    local i=1

    user_args=("$@")
    ssh_args=("${SSH_COMMON_OPTS[@]}")

    while (( i <= ${#user_args[@]} )); do
        arg="${user_args[$i]}"

        case "$arg" in
            --)
                (( i++ ))
                destination="${user_args[$i]-}"
                break
                ;;

            -i|-l|-p|-o)
                option_key="$arg"
                value="${user_args[$((i + 1))]-}"

                case "$option_key" in
                    -i) has_identity=1 ;;
                    -l) has_user=1 ;;
                    -p) has_port=1 ;;
                    -o)
                        option_key="${value%%=*}"
                        option_key="${option_key:l}"

                        case "$option_key" in
                            identityfile) has_identity=1 ;;
                            port) has_port=1 ;;
                            user) has_user=1 ;;
                        esac
                        ;;
                esac

                (( i += 2 ))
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
                option_key="${option_key:l}"

                case "$option_key" in
                    identityfile) has_identity=1 ;;
                    port) has_port=1 ;;
                    user) has_user=1 ;;
                esac
                ;;

            -B?*|-b?*|-c?*|-D?*|-E?*|-e?*|-F?*|-I?*|-J?*|-L?*|-m?*|-O?*|-R?*|-S?*|-W?*|-w?*)
                ;;

            -B|-b|-c|-D|-E|-e|-F|-I|-J|-L|-m|-O|-R|-S|-W|-w)
                (( i += 2 ))
                continue
                ;;

            -*)
                (( i++ ))
                continue
                ;;

            *)
                destination="$arg"
                break
                ;;
        esac

        (( i++ ))
    done

    if [[ -n "$SSH_DEFAULT_IDENTITY" ]] && (( ! has_identity )); then
        ssh_args+=(-i "$SSH_DEFAULT_IDENTITY")
    fi

    if [[ -n "$SSH_DEFAULT_PORT" && "$SSH_DEFAULT_PORT" != "22" ]] \
        && (( ! has_port )); then
        ssh_args+=(-p "$SSH_DEFAULT_PORT")
    fi

    if [[ -n "$SSH_DEFAULT_USER" ]] \
        && (( ! has_user )) \
        && [[ -n "$destination" && "$destination" != -* \
            && "$destination" != *@* && "$destination" != *:* ]]; then
        ssh_args+=(-l "$SSH_DEFAULT_USER")
    fi

    command ssh "${ssh_args[@]}" "$@"
}

# --- Connection aliases ------------------------------------------------------

alias sshv='ssh -v'
alias sshvv='ssh -vvv'
alias sshT='ssh -t'
alias sshN='ssh -N'
alias sshf='ssh -f'

# --- Public key distribution -------------------------------------------------

ssh-copy-id-default() {
    local key=""

    if (( $# > 0 )) && [[ -f "$1" ]]; then
        key="$1"
        shift
    elif [[ -n "$SSH_DEFAULT_IDENTITY" \
        && -f "${SSH_DEFAULT_IDENTITY}.pub" ]]; then
        key="${SSH_DEFAULT_IDENTITY}.pub"
    elif [[ -f "$HOME/.ssh/id_ed25519.pub" ]]; then
        key="$HOME/.ssh/id_ed25519.pub"
    elif [[ -f "$HOME/.ssh/id_rsa.pub" ]]; then
        key="$HOME/.ssh/id_rsa.pub"
    else
        print -u2 "ssh-copy-id-default: no public key found in ~/.ssh/"
        return 1
    fi

    if (( $# < 1 )); then
        print -u2 "Usage: sshkey [public_key] <host> [ssh-copy-id options...]"
        return 2
    fi

    if (( ! $+commands[ssh-copy-id] )); then
        print -u2 "ssh-copy-id-default: ssh-copy-id is unavailable"
        return 127
    fi

    command ssh-copy-id -i "$key" "$@"
}

alias sshkey='ssh-copy-id-default'

# --- Remote command helpers --------------------------------------------------

sshrun() {
    if (( $# < 2 )); then
        print -u2 "Usage: sshrun <host> <command...>"
        return 2
    fi

    local host="$1"
    shift

    ssh "$host" "$@"
}

sshroot() {
    if (( $# != 1 )); then
        print -u2 "Usage: sshroot <host>"
        return 2
    fi

    ssh -t "$1" 'sudo -i'
}

# --- Tunnelling helpers ------------------------------------------------------

# Local forwarding:
# sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]

sshl() {
    if (( $# < 4 )); then
        print -u2 \
            "Usage: sshl <local_port> <remote_host> <remote_port> <ssh_target> [ssh args...]"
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
    if (( $# < 4 )); then
        print -u2 \
            "Usage: sshr <remote_port> <local_host> <local_port> <ssh_target> [ssh args...]"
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
    if (( $# < 2 )); then
        print -u2 "Usage: sshs <local_port> <ssh_target> [ssh args...]"
        return 2
    fi

    local local_port="$1"
    local target="$2"

    shift 2

    print "SOCKS5 proxy on 127.0.0.1:${local_port} via ${target} (Ctrl-C to stop)"

    ssh -N -D "$local_port" "$@" "$target"
}

# --- Connection checks -------------------------------------------------------

sshping() {
    if (( $# < 1 )); then
        print -u2 "Usage: sshping <host> [ssh options...]"
        return 2
    fi

    local host="$1"
    local start_time=$SECONDS
    local status

    shift

    ssh -o BatchMode=yes \
        -o ConnectTimeout=5 \
        "$@" "$host" true

    status=$?

    if (( status == 0 )); then
        print -P "%F{green}OK%f ${host} (${(( SECONDS - start_time ))}s)"
    else
        print -P "%F{red}FAIL%f ${host} (exit ${status})"
    fi

    return "$status"
}

# Display effective OpenSSH configuration for a host.
# This does not include defaults injected by the shell wrapper.

sshshow() {
    if (( $# != 1 )); then
        print -u2 "Usage: sshshow <host>"
        return 2
    fi

    command ssh -G "$1" | command sort
}

# --- Agent and key management -----------------------------------------------

ssh-agent-start() {
    local agent_status

    if [[ -n "${SSH_AUTH_SOCK-}" ]] && (( $+commands[ssh-add] )); then
        command ssh-add -l >/dev/null 2>&1
        agent_status=$?

        if (( agent_status <= 1 )); then
            print "SSH agent already running: ${SSH_AUTH_SOCK}"
            return 0
        fi
    fi

    if (( ! $+commands[ssh-agent] )); then
        print -u2 "ssh-agent-start: ssh-agent is unavailable"
        return 127
    fi

    local agent_output

    if ! agent_output="$(command ssh-agent -s)"; then
        print -u2 "ssh-agent-start: failed to start ssh-agent"
        return 1
    fi

    if ! eval "$agent_output" >/dev/null; then
        print -u2 "ssh-agent-start: failed to initialize agent environment"
        return 1
    fi

    if [[ -z "${SSH_AUTH_SOCK-}" ]]; then
        print -u2 "ssh-agent-start: SSH_AUTH_SOCK was not initialized"
        return 1
    fi

    print "SSH agent started: ${SSH_AUTH_SOCK}"
}

alias sshagent='ssh-agent-start'

ssh-add-default() {
    local key="${1:-}"

    if (( ! $+commands[ssh-add] )); then
        print -u2 "ssh-add-default: ssh-add is unavailable"
        return 127
    fi

    if [[ -z "$key" ]]; then
        if [[ -n "$SSH_DEFAULT_IDENTITY" \
            && -f "$SSH_DEFAULT_IDENTITY" ]]; then
            key="$SSH_DEFAULT_IDENTITY"
        elif [[ -f "$HOME/.ssh/id_ed25519" ]]; then
            key="$HOME/.ssh/id_ed25519"
        elif [[ -f "$HOME/.ssh/id_rsa" ]]; then
            key="$HOME/.ssh/id_rsa"
        else
            print -u2 "ssh-add-default: no identity found in ~/.ssh/"
            return 1
        fi
    fi

    command ssh-add "$key"
}

alias sshadd='ssh-add-default'

sshlist() {
    if (( ! $+commands[ssh-add] )); then
        print -u2 "sshlist: ssh-add is unavailable"
        return 127
    fi

    command ssh-add -l
}

# --- Configuration helpers ---------------------------------------------------

# List direct Host declarations from ~/.ssh/config.
# Include directives are not expanded.

sshhosts() {
    local config_file="${1:-$HOME/.ssh/config}"

    if [[ ! -r "$config_file" ]]; then
        return 0
    fi

    command awk '
        tolower($1) == "host" {
            for (i = 2; i <= NF; i++) {
                if ($i !~ /^[*!?]/) {
                    print $i
                }
            }
        }
    ' "$config_file" | command sort -u
}

# --- SCP helpers -------------------------------------------------------------

# Generic SCP transfer helper.
#
# Download:
#   sshget <host:path> <local_path>
#
# Upload:
#   sshput <local_path> <host:path>

sshget() {
    if (( ! $+commands[scp] )); then
        print -u2 "sshget: scp is unavailable"
        return 127
    fi

    command scp -o ServerAliveInterval=30 "$@"
}

alias sshput='sshget'

# --- Zsh completion ----------------------------------------------------------

_ssh_aliases_hosts() {
    local -a hosts

    hosts=("${(@f)$(sshhosts)}")

    if (( ${#hosts[@]} )); then
        compadd -- "${hosts[@]}"
    fi
}

if (( $+functions[compdef] )); then
    compdef _ssh_aliases_hosts sshrun sshroot sshping sshshow
fi
