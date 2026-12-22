
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
ZSH_BIN="${ZSH_BIN:-zsh}"

if ! command -v "$ZSH_BIN" >/dev/null 2>&1; then
  printf 'SKIP: Zsh is not installed.\n' >&2
  exit 77
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/home/.local/bin"

printf '%s\n' 'Test 1: syntax validation'

for file in "$ROOT"/zsh/.zshenv "$ROOT"/zsh/*.zsh; do
  "$ZSH_BIN" -n "$file"
done

printf '%s\n' 'Test 2: XDG defaults and PATH preservation'

env \
  HOME="$TMP_DIR/home" \
  PATH="$TMP_DIR/home/.local/bin:/usr/bin:/bin" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshenv" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    [[ "$XDG_CONFIG_HOME" == "$HOME/.config" ]]
    [[ "$XDG_CACHE_HOME" == "$HOME/.cache" ]]
    [[ "$XDG_DATA_HOME" == "$HOME/.local/share" ]]
    [[ "$XDG_STATE_HOME" == "$HOME/.local/state" ]]
    [[ "$ZDOTDIR" == "$HOME/.config/zsh" ]]

    [[ "$PATH" == "$HOME/.local/bin:/usr/bin:/bin" ]]
    [[ ! -e "$HOME/.config" ]]
  '

printf '%s\n' 'Test 3: preserve existing XDG values and ZDOTDIR'

env \
  HOME="$TMP_DIR/home" \
  XDG_CONFIG_HOME="$TMP_DIR/custom-config" \
  XDG_CACHE_HOME="$TMP_DIR/custom-cache" \
  XDG_DATA_HOME="$TMP_DIR/custom-data" \
  XDG_STATE_HOME="$TMP_DIR/custom-state" \
  ZDOTDIR="$TMP_DIR/custom-zsh" \
  PATH="/usr/bin:/bin" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshenv" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    [[ "$XDG_CONFIG_HOME" == "$HOME/../custom-config" ]] ||
      [[ "$XDG_CONFIG_HOME" == "$HOME/../custom-config" ]] ||
      [[ "$XDG_CONFIG_HOME" == *"/custom-config" ]]

    [[ "$ZDOTDIR" == *"/custom-zsh" ]]
  '

printf '%s\n' 'Test 4: non-interactive isolation'

env \
  HOME="$TMP_DIR/home" \
  ZDOTDIR="$ROOT/zsh" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"
    [[ ! -o AUTO_CD ]]
  '

printf '%s\n' 'Test 5: interactive initialization'

env \
  HOME="$TMP_DIR/home" \
  ZDOTDIR="$ROOT/zsh" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"

    [[ -o AUTO_CD ]]
    [[ -o NO_BEEP ]]
    [[ -o NUMERIC_GLOB_SORT ]]
    [[ "$HISTFILE" == "$HOME/.zsh_history" ]]
  '

printf '%s\n' 'PASS: Zsh startup foundation tests.'
