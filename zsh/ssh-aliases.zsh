# =============================================================================
# ssh-aliases.zsh
#
# SPDX-License-Identifier: MIT
#
# SSH aliases and interactive helpers for Zsh.
#
# Responsibilities:
#   - Provide optional SSH connection defaults.
#   - Provide SSH connection, key, tunnel, and remote execution helpers.
#   - Provide SSH agent helpers.
#   - Provide SSH host discovery and completion.
#   - Provide SCP shortcuts.
#
# Ownership:
#   HETFS Shell Config owns these shell-level helpers.
#   OpenSSH owns SSH configuration, keys, agents, and host verification.
#
# Safety:
#   - No installation or network access during initialization.
#   - No SSH agent is started automatically.
#   - Host-key verification remains enabled.
#   - Missing external commands are handled gracefully.
# =============================================================================

# Load only when OpenSSH is available.
(( $+commands[ssh] )) || return 0

# Prevent duplicate initialization.
if (( ${+_HETFS_SSH_ALIASES_LOADED} )); then
    return 0
fi

typeset -g _HETFS_SSH_ALIASES_LOADED=1

# -----------------------------------------------------------------------------
# Connection defaults
# -----------------------------------------------------------------------------

# Optional defaults. Define these in your local Zsh configuration.
#
# SSH_DEFAULT_USER="admin"
# SSH_DEFAULT_IDENTITY="$HOME/.ssh/id_ed25519"
# SSH_DEFAULT_PORT="22"

: ${SSH_DEFAULT_USER:=}
: ${SSH_DEFAULT_IDENTITY:=}
: ${SSH_DEFAULT_PORT:=22}

# Common connection options.
typeset -ga SSH_COMMON_OPTS=(
    -o ServerAliveInterval=30
    -o ServerAliveCountMax=3
    -o AddKeysToAgent=yes
    -o Compression=yes
)

# -----------------------------------------------------------------------------
# SSH wrapper
# -----------------------------------------------------------------------------

# Apply configured defaults when connecting to a host.
#
# Examples:
#   ssh server
#   ssh user@server
#   ssh -p 2222 server
#
# Explicit user, identity, and port arguments take precedence.
ssh() {
    local -a ssh_args
    local arg
    local has_identity=0
    local has_port=0
    local first_argument

    ssh_args=("${SSH_COMMON_OPTS[@]}")

    for arg in "$@"; do
        case "$arg" in
            -i|-oIdentityFile=*|-o|IdentityFile=*)
                has_identity=1
                ;;
            -p|-oPort=*|-o|Port=*)
                has_port=1
                ;;
        esac
    done

    if [[ -n "$SSH_DEFAULT_IDENTITY" ]] && (( ! has_identity )); then
        ssh_args+=(-i "$SSH_DEFAULT_IDENTITY")
    fi

    if [[ -n "$SSH_DEFAULT_PORT" && "$SSH_DEFAULT_PORT" != "22" ]] \
        && (( ! has_port )); then
        ssh_args+=(-p "$SSH_DEFAULT_PORT")
    fi

    # Apply the default user only when the first argument is a bare hostname.
    first_argument="${1-}"

    if [[ -n "$SSH_DEFAULT_USER" \
        && -n "$first_argument" \
        && "$first_argument" != -* \
        && "$first_argument" != *@* \
        && "$first_argument" != *:* ]]; then
        ssh_args+=(-l "$SSH_DEFAULT_USER")
    fi

    command ssh "${ssh_args[@]}" "$@"
}

# -----------------------------------------------------------------------------
# SSH connection shortcuts
# -----------------------------------------------------------------------------

alias sshv='ssh -v'
alias sshvv='ssh -vv'
alias sshT='ssh -T'
alias sshN='ssh -N'
alias sshf='ssh -F'

# -----------------------------------------------------------------------------
# SSH key management
# -----------------------------------------------------------------------------

# Copy a public key to a remote host.
#
# Usage:
#   sshkey user@server
#   sshkey ~/.ssh/custom_key.pub user@server

ssh-copy-id-default() {
    local key
    local target

    if (( $# == 0 )); then
        print -u2 "Usage: ssh-copy-id-default [public_key] <user@host>"
        return 2
    fi

    if [[ -f "$1" ]]; then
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
        print -u2 "Error: No public key found."
        return 1
    fi

    if (( $# == 0 )); then
        print -u2 "Error: A remote host is required."
        return 2
    fi

    if (( ! $+commands[ssh-copy-id] )); then
        print -u2 "Error: ssh-copy-id is not installed."
        return 127
    fi

    target="$1"
    shift

    command ssh-copy-id -i "$key" "$target" "$@"
}

alias sshkey='ssh-copy-id-default'

# -----------------------------------------------------------------------------
# Remote execution
# -----------------------------------------------------------------------------

# Execute a command on a remote host.
#
# Usage:
#   sshrun user@server uptime
#   sshrun server "sudo systemctl status sshd"

sshrun() {
    if (( $# < 2 )); then
        print -u2 "Usage: sshrun <host> <command> [arguments...]"
        return 2
    fi

    local host="$1"
    shift

    ssh "$host" "$@"
}

# Open a remote shell with sudo privileges.
#
# Usage:
#   sshroot user@server

sshroot() {
    if (( $# != 1 )); then
        print -u2 "Usage: sshroot <host>"
        return 2
    fi

    ssh -t "$1" 'sudo -i'
}

# -----------------------------------------------------------------------------
# SSH tunnels
# -----------------------------------------------------------------------------

# Local port forwarding.
#
# Usage:
#   sshl user@server 8080 127.0.0.1 80

sshl() {
    if (( $# != 4 )); then
        print -u2 "Usage: sshl <host> <local_port> <remote_host> <remote_port>"
        return 2
    fi

    local host="$1"
    local local_port="$2"
    local remote_host="$3"
    local remote_port="$4"

    ssh -N -L "${local_port}:${remote_host}:${remote_port}" "$host"
}

# Remote port forwarding.
#
# Usage:
#   sshr user@server 8080 127.0.0.1 80

sshr() {
    if (( $# != 4 )); then
        print -u2 "Usage: sshr <host> <remote_port> <local_host> <local_port>"
        return 2
    fi

    local host="$1"
    local remote_port="$2"
    local local_host="$3"
    local local_port="$4"

    ssh -N -R "${remote_port}:${local_host}:${local_port}" "$host"
}

# SOCKS proxy.
#
# Usage:
#   sshs user@server 1080

sshs() {
    if (( $# < 1 || $# > 2 )); then
        print -u2 "Usage: sshs <host> [local_port]"
        return 2
    fi

    local host="$1"
    local port="${2:-1080}"

    ssh -N -D "$port" "$host"
}

# -----------------------------------------------------------------------------
# Connection diagnostics
# -----------------------------------------------------------------------------

# Test SSH connectivity to a host.
#
# Usage:
#   sshping user@server

sshping() {
    if (( $# != 1 )); then
        print -u2 "Usage: sshping <host>"
        return 2
    fi

    local host="$1"
    local start_time=$SECONDS
    local status

    ssh -o BatchMode=yes \
        -o ConnectTimeout=5 \
        "$host" true

    status=$?

    if (( status == 0 )); then
        print -P "%F{green}OK%f ${host} (${(( SECONDS - start_time ))}s)"
    else
        print -P "%F{red}FAIL%f ${host} (exit ${status})"
    fi

    return "$status"
}

# Display effective OpenSSH configuration for a host.
#
# Note: This displays OpenSSH configuration, not defaults injected by
# the shell-level ssh() wrapper.

sshshow() {
    if (( $# != 1 )); then
        print -u2 "Usage: sshshow <host>"
        return 2
    fi

    command ssh -G "$1" | command sort
}

# -----------------------------------------------------------------------------
# SSH agent helpers
# -----------------------------------------------------------------------------

# Start an SSH agent only when explicitly requested.
#
# Usage:
#   ssh-agent-start

ssh-agent-start() {
    if [[ -n "${SSH_AUTH_SOCK-}" ]] \
        && command ssh-add -l >/dev/null 2>&1; then
        print "SSH agent is already running."
        return 0
    fi

    local agent_output

    if ! agent_output="$(command ssh-agent -s)"; then
        print -u2 "Error: Unable to start SSH agent."
        return 1
    fi

    eval "$agent_output" >/dev/null

    if [[ -z "${SSH_AUTH_SOCK-}" ]]; then
        print -u2 "Error: SSH agent environment was not initialized."
        return 1
    fi

    print "SSH agent started."
}

alias sshagent='ssh-agent-start'

# Add the default private key to the agent.
#
# Usage:
#   ssh-add-default [private_key]

ssh-add-default() {
    local key="${1:-}"

    if (( ! $+commands[ssh-add] )); then
        print -u2 "Error: ssh-add is not installed."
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
            print -u2 "Error: No default private key found."
            return 1
        fi
    fi

    command ssh-add "$key"
}

alias sshadd='ssh-add-default'

# List keys currently loaded in the agent.
alias sshlist='ssh-add -l'

# -----------------------------------------------------------------------------
# SSH host discovery
# -----------------------------------------------------------------------------

# List concrete host aliases from ~/.ssh/config.
#
# This reads direct Host declarations. It does not resolve Include directives.

sshhosts() {
    local config_file="$HOME/.ssh/config"

    if [[ ! -r "$config_file" ]]; then
        return 0
    fi

    command awk '
        /^[[:space:]]*Host[[:space:]]+/ {
            for (i = 2; i <= NF; i++) {
                if ($i !~ /[*?!]/) {
                    print $i
                }
            }
        }
    ' "$config_file" | command sort -u
}

# -----------------------------------------------------------------------------
# SCP helpers
# -----------------------------------------------------------------------------

# Generic SCP transfer helper.
#
# Download:
#   sshget user@server:/remote/file ./local-file
#
# Upload:
#   sshput ./local-file user@server:/remote/file

sshget() {
    if (( ! $+commands[scp] )); then
        print -u2 "Error: scp is not installed."
        return 127
    fi

    command scp -o ServerAliveInterval=30 "$@"
}

alias sshput='sshget'

# -----------------------------------------------------------------------------
# Zsh completion
# -----------------------------------------------------------------------------

# Register host completion for the custom SSH helper functions.
# The completion system must already be initialized with compinit.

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
