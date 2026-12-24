#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
OWNERSHIP="$ROOT/bash/modules/ownership.bash"
SSH_MODULE="$ROOT/bash/modules/ssh-aliases.bash"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

FAKE_BIN="$TMP_DIR/bin"
CAPTURE="$TMP_DIR/ssh-arguments"

mkdir -p "$FAKE_BIN"

cat > "$FAKE_BIN/ssh" <<'FAKE_SSH'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$SSH_CAPTURE_FILE"
FAKE_SSH

chmod +x "$FAKE_BIN/ssh"

PASS_COUNT=0
FAIL_COUNT=0

pass() {
  printf 'PASS: %s\n' "$1"
  PASS_COUNT=$((PASS_COUNT + 1))
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  FAIL_COUNT=$((FAIL_COUNT + 1))
}

run_ssh() {
  : > "$CAPTURE"

  SSH_CAPTURE_FILE="$CAPTURE" \
  PATH="$FAKE_BIN:$PATH" \
  SSH_DEFAULT_IDENTITY="${SSH_DEFAULT_IDENTITY:-}" \
  SSH_DEFAULT_PORT="${SSH_DEFAULT_PORT:-2222}" \
  SSH_DEFAULT_USER="${SSH_DEFAULT_USER:-}" \
  bash --noprofile --norc -c '
    source "$1"
    source "$2"
    shift 2
    ssh "$@"
  ' _ "$OWNERSHIP" "$SSH_MODULE" "$@"
}

assert_arguments() {
  local description=$1
  shift

  local -a expected=("$@")
  local -a actual=()

  mapfile -t actual < "$CAPTURE"

  if [[ ${#actual[@]} -ne ${#expected[@]} ]]; then
    fail "$description: argument count mismatch"
    printf '  Expected: %s\n' "${expected[*]}" >&2
    printf '  Actual:   %s\n' "${actual[*]}" >&2
    return
  fi

  local index

  for index in "${!expected[@]}"; do
    if [[ ${actual[index]} != "${expected[index]}" ]]; then
      fail "$description: argument mismatch at index $index"
      printf '  Expected: %s\n' "${expected[*]}" >&2
      printf '  Actual:   %s\n' "${actual[*]}" >&2
      return
    fi
  done

  pass "$description"
}

# ---------------------------------------------------------------------------
# Explicit options
# ---------------------------------------------------------------------------

run_ssh -p 2200 example.com

assert_arguments \
  'separate port option suppresses configured port' \
  -p 2200 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  example.com

run_ssh -p2200 example.com

assert_arguments \
  'attached port option suppresses configured port' \
  -p2200 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  example.com

# ---------------------------------------------------------------------------
# Explicit identity and username
# ---------------------------------------------------------------------------

run_ssh -i custom-key example.com

assert_arguments \
  'explicit identity suppresses configured identity' \
  -i custom-key \
  -p 2222 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  example.com

run_ssh -l deploy example.com

assert_arguments \
  'explicit username suppresses configured username' \
  -l deploy \
  -p 2222 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  example.com

# ---------------------------------------------------------------------------
# OpenSSH options with arguments
# ---------------------------------------------------------------------------

local_options=(
  -B interface0
  -b 127.0.0.1
  -c aes256-gcm@openssh.com
  -D 8080
  -E ssh.log
  -e '~'
  -F custom.conf
  -I provider
  -J bastion
  -L 8080:localhost:80
  -m hmac-sha2-256
  -O check
  -Q cipher
  -R 9090:localhost:90
  -S control.sock
  -W localhost:80
  -w 0:0
)

for (( index = 0; index < ${#local_options[@]}; index += 2 )); do
  option=${local_options[index]}
  value=${local_options[index + 1]}

  run_ssh "$option" "$value" example.com

  assert_arguments \
    "$option consumes its separate argument" \
    "$option" "$value" \
    -p 2222 \
    -o ServerAliveInterval=30 \
    -o ServerAliveCountMax=3 \
    -o AddKeysToAgent=yes \
    -o Compression=yes \
    example.com
done

# ---------------------------------------------------------------------------
# Destination and remote command
# ---------------------------------------------------------------------------

run_ssh example.com 'printf hello'

assert_arguments \
  'remote command remains after destination' \
  -p 2222 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  example.com \
  'printf hello'

# ---------------------------------------------------------------------------
# Option terminator
# ---------------------------------------------------------------------------

run_ssh -- -example-host 'printf hello'

assert_arguments \
  'option terminator and following arguments are preserved' \
  -p 2222 \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o AddKeysToAgent=yes \
  -o Compression=yes \
  -- \
  -example-host \
  'printf hello'

# ---------------------------------------------------------------------------
# Malformed input
# ---------------------------------------------------------------------------

: > "$CAPTURE"

if run_ssh -p; then
  fail 'missing port argument is rejected'
else
  if [[ ! -s $CAPTURE ]]; then
    pass 'missing port argument is rejected before execution'
  else
    fail 'missing port argument reached SSH executable'
  fi
fi

: > "$CAPTURE"

if run_ssh -p -v example.com; then
  fail 'option used as missing port argument is rejected'
else
  if [[ ! -s $CAPTURE ]]; then
    pass 'option used as missing port argument is rejected before execution'
  else
    fail 'malformed port argument reached SSH executable'
  fi
fi

: > "$CAPTURE"

if run_ssh -o example.com; then
  fail 'missing SSH configuration option argument is rejected'
else
  if [[ ! -s $CAPTURE ]]; then
    pass 'missing configuration option is rejected before execution'
  else
    fail 'malformed configuration option reached SSH executable'
  fi
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------

printf '\nResults: %d passed, %d failed.\n' \
  "$PASS_COUNT" "$FAIL_COUNT"

if (( FAIL_COUNT > 0 )); then
  exit 1
fi

printf '%s\n' 'All SSH wrapper tests passed.'
