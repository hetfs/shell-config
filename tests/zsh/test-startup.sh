#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
ZSH_BIN="${ZSH_BIN:-zsh}"
SCRIPT_BIN="${SCRIPT_BIN:-script}"

if ! command -v "$ZSH_BIN" >/dev/null 2>&1; then
  printf 'SKIP: Zsh is not installed.\n' >&2
  exit 77
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

HOME_DIR="$TMP_DIR/home"
FIXTURE_DIR="$TMP_DIR/fixture"

mkdir -p "$HOME_DIR/.local/bin" "$FIXTURE_DIR"

# ---------------------------------------------------------------------------
# Test helpers
# ---------------------------------------------------------------------------

pass() {
  printf 'PASS: %s\n' "$1"
}

create_fixture() {
  local module

  # Each test starts with a clean fixture directory.
  rm -rf "$FIXTURE_DIR"
  mkdir -p "$FIXTURE_DIR"

  for module in \
    editor.zsh \
    options.zsh \
    history.zsh \
    completion.zsh \
    prompt.zsh
  do
    printf '# Test fixture: %s\n' "$module" > "$FIXTURE_DIR/$module"
  done
}

# ---------------------------------------------------------------------------
# Test 1: syntax validation
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 1: syntax validation'

for file in "$ROOT"/zsh/.zshenv "$ROOT"/zsh/.zshrc "$ROOT"/zsh/*.zsh; do
  "$ZSH_BIN" -n "$file"
done

pass 'Zsh startup files and modules have valid syntax.'

# ---------------------------------------------------------------------------
# Test 2: XDG defaults and PATH preservation
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 2: XDG defaults and PATH preservation'

env \
  HOME="$HOME_DIR" \
  PATH="$HOME_DIR/.local/bin:/usr/bin:/bin" \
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

pass 'XDG defaults and PATH behavior are correct.'

# ---------------------------------------------------------------------------
# Test 3: preserve explicit XDG values and ZDOTDIR
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 3: preserve existing XDG values and ZDOTDIR'

EXPECTED_CONFIG_HOME="$TMP_DIR/custom-config"
EXPECTED_CACHE_HOME="$TMP_DIR/custom-cache"
EXPECTED_DATA_HOME="$TMP_DIR/custom-data"
EXPECTED_STATE_HOME="$TMP_DIR/custom-state"
EXPECTED_ZDOTDIR="$TMP_DIR/custom-zsh"

env \
  HOME="$HOME_DIR" \
  XDG_CONFIG_HOME="$EXPECTED_CONFIG_HOME" \
  XDG_CACHE_HOME="$EXPECTED_CACHE_HOME" \
  XDG_DATA_HOME="$EXPECTED_DATA_HOME" \
  XDG_STATE_HOME="$EXPECTED_STATE_HOME" \
  ZDOTDIR="$EXPECTED_ZDOTDIR" \
  PATH="/usr/bin:/bin" \
  EXPECTED_CONFIG_HOME="$EXPECTED_CONFIG_HOME" \
  EXPECTED_CACHE_HOME="$EXPECTED_CACHE_HOME" \
  EXPECTED_DATA_HOME="$EXPECTED_DATA_HOME" \
  EXPECTED_STATE_HOME="$EXPECTED_STATE_HOME" \
  EXPECTED_ZDOTDIR="$EXPECTED_ZDOTDIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshenv" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    assert_equal() {
      local name="$1"
      local actual="$2"
      local expected="$3"

      if [[ "$actual" != "$expected" ]]; then
        print -u2 -- "FAIL: $name"
        print -u2 -- "  Expected: $expected"
        print -u2 -- "  Actual:   $actual"
        return 1
      fi
    }

    assert_equal "XDG_CONFIG_HOME" \
      "$XDG_CONFIG_HOME" "$EXPECTED_CONFIG_HOME"

    assert_equal "XDG_CACHE_HOME" \
      "$XDG_CACHE_HOME" "$EXPECTED_CACHE_HOME"

    assert_equal "XDG_DATA_HOME" \
      "$XDG_DATA_HOME" "$EXPECTED_DATA_HOME"

    assert_equal "XDG_STATE_HOME" \
      "$XDG_STATE_HOME" "$EXPECTED_STATE_HOME"

    assert_equal "ZDOTDIR" \
      "$ZDOTDIR" "$EXPECTED_ZDOTDIR"

    assert_equal "PATH" \
      "$PATH" "$HOME/.local/bin:/usr/bin:/bin"
  '

pass 'Explicit XDG values and ZDOTDIR are preserved.'

# ---------------------------------------------------------------------------
# Test 4: non-interactive isolation
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 4: non-interactive isolation'

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$ROOT/zsh" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    [[ ! -o AUTO_CD ]]
    [[ ! -o NO_BEEP ]]
    [[ ! -o NUMERIC_GLOB_SORT ]]
    (( ! ${+_HETFS_ZSHRC_INITIALIZED} ))
  '

pass 'Non-interactive shells skip interactive configuration.'

# ---------------------------------------------------------------------------
# Test 5: preserve user functions and prevent repeat initialization
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 5: preserve user functions and prevent repeat initialization'

create_fixture

cat > "$FIXTURE_DIR/aliases.zsh" <<'FIXTURE'
print -r -- 'aliases-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_LOG="$TMP_DIR/module-log" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    _hetfs_zsh_load_module() {
      print -r -- "user-required-loader"
    }

    _hetfs_zsh_load_optional_module() {
      print -r -- "user-optional-loader"
    }

    source "$HETFS_TEST_FILE"

    [[ "$(_hetfs_zsh_load_module)" == "user-required-loader" ]]
    [[ "$(_hetfs_zsh_load_optional_module)" == "user-optional-loader" ]]

    source "$HETFS_TEST_FILE"

    [[ "$(_hetfs_zsh_load_module)" == "user-required-loader" ]]
    [[ "$(_hetfs_zsh_load_optional_module)" == "user-optional-loader" ]]

    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  '

[[ "$(cat "$TMP_DIR/module-log")" == 'aliases-loaded' ]]

pass 'User functions survive and successful initialization runs once.'

# ---------------------------------------------------------------------------
# Test 6: optional module failure does not block later modules
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 6: optional module failure handling'

create_fixture

cat > "$FIXTURE_DIR/eza-aliases.zsh" <<'FIXTURE'
return 1
FIXTURE

cat > "$FIXTURE_DIR/aliases.zsh" <<'FIXTURE'
print -r -- 'aliases-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_LOG="$TMP_DIR/optional-log" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"
    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  ' 2>"$TMP_DIR/optional.stderr"

grep -Fq 'optional module failed:' "$TMP_DIR/optional.stderr"
grep -Fq 'eza-aliases.zsh' "$TMP_DIR/optional.stderr"
[[ "$(cat "$TMP_DIR/optional-log")" == 'aliases-loaded' ]]

pass 'Optional failures are reported without blocking later modules.'

# ---------------------------------------------------------------------------
# Test 7: required module failure stops initialization
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 7: required module failure handling'

create_fixture
rm "$FIXTURE_DIR/editor.zsh"

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    if source "$HETFS_TEST_FILE"; then
      exit 1
    fi

    (( ! ${+_HETFS_ZSHRC_INITIALIZED} ))
  ' 2>"$TMP_DIR/required.stderr"

grep -Fq 'required module is missing or unreadable:' "$TMP_DIR/required.stderr"
grep -Fq 'editor.zsh' "$TMP_DIR/required.stderr"

pass 'Required module failures stop initialization.'

# ---------------------------------------------------------------------------
# Test 8: real interactive initialization
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 8: interactive initialization'

if ! command -v "$SCRIPT_BIN" >/dev/null 2>&1; then
  printf 'ERROR: The script utility is required for interactive Zsh tests.\n' >&2
  exit 1
fi

ZSH_CODE='
  source "$HETFS_TEST_FILE"

  [[ -o AUTO_CD ]]
  [[ -o NO_BEEP ]]
  [[ -o NUMERIC_GLOB_SORT ]]

  [[ "$HISTSIZE" == 100000 ]]
  [[ "$SAVEHIST" == 100000 ]]
  [[ "$HISTFILE" == "$HOME/.zsh_history" ]]

  [[ -o APPEND_HISTORY ]]
  [[ -o SHARE_HISTORY ]]
  [[ -o HIST_IGNORE_DUPS ]]
  [[ -o HIST_IGNORE_SPACE ]]
  [[ -o HIST_EXPIRE_DUPS_FIRST ]]
  [[ -o HIST_FIND_NO_DUPS ]]
  [[ -o HIST_SAVE_NO_DUPS ]]

  (( ${+_HETFS_ZSHRC_INITIALIZED} ))
'

ZSH_COMMAND="\"$ZSH_BIN\" -f -i -c '$ZSH_CODE'"

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$ROOT/zsh" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$SCRIPT_BIN" -q -e -c "$ZSH_COMMAND" /dev/null </dev/null

pass 'Interactive configuration initializes shell options and history defaults.'

# ---------------------------------------------------------------------------
# Test 9: preserve explicit history configuration
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 9: preserve explicit history configuration'

CUSTOM_HISTFILE="$TMP_DIR/custom-history"

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$ROOT/zsh" \
  HISTSIZE=2500 \
  SAVEHIST=3000 \
  HISTFILE="$CUSTOM_HISTFILE" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"

    [[ "$HISTSIZE" == 2500 ]]
    [[ "$SAVEHIST" == 3000 ]]
    [[ "$HISTFILE" == "'"$CUSTOM_HISTFILE"'" ]]
  '

pass 'Explicit history limits and HISTFILE are preserved.'

# ---------------------------------------------------------------------------
# Test 10: history and shell-option opt-outs
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 10: configuration opt-outs'

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$ROOT/zsh" \
  HETFS_ZSH_AUTO_CD=0 \
  HETFS_ZSH_NO_BEEP=0 \
  HETFS_ZSH_NUMERIC_GLOB_SORT=0 \
  HETFS_ZSH_APPEND_HISTORY=0 \
  HETFS_ZSH_SHARE_HISTORY=0 \
  HETFS_ZSH_HIST_IGNORE_DUPS=0 \
  HETFS_ZSH_HIST_IGNORE_SPACE=0 \
  HETFS_ZSH_HIST_EXPIRE_DUPS_FIRST=0 \
  HETFS_ZSH_HIST_FIND_NO_DUPS=0 \
  HETFS_ZSH_HIST_SAVE_NO_DUPS=0 \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"

    [[ ! -o AUTO_CD ]]
    [[ ! -o NO_BEEP ]]
    [[ ! -o NUMERIC_GLOB_SORT ]]

    [[ ! -o APPEND_HISTORY ]]
    [[ ! -o SHARE_HISTORY ]]
    [[ ! -o HIST_IGNORE_DUPS ]]
    [[ ! -o HIST_IGNORE_SPACE ]]
    [[ ! -o HIST_EXPIRE_DUPS_FIRST ]]
    [[ ! -o HIST_FIND_NO_DUPS ]]
    [[ ! -o HIST_SAVE_NO_DUPS ]]
  '

pass 'Shell-option and history opt-outs are respected.'

# ---------------------------------------------------------------------------
# Test 11: select the existing XDG history directory
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 11: XDG history-file selection'

XDG_STATE_DIR="$TMP_DIR/state"
mkdir -p "$XDG_STATE_DIR/zsh"

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$ROOT/zsh" \
  XDG_STATE_HOME="$XDG_STATE_DIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"

    [[ "$HISTFILE" == "'"$XDG_STATE_DIR"'/zsh/history" ]]
  '

pass 'An existing writable XDG state directory is preferred.'

# ---------------------------------------------------------------------------
# Test 12: use the default Zsh configuration directory
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 12: default Zsh configuration directory'

FALLBACK_DIR="$HOME_DIR/.config/zsh"
mkdir -p "$FALLBACK_DIR"

for module in \
  editor.zsh \
  options.zsh \
  history.zsh \
  completion.zsh \
  prompt.zsh
do
  printf '# Test fixture: %s\n' "$module" > "$FALLBACK_DIR/$module"
done

cat > "$FALLBACK_DIR/aliases.zsh" <<'FIXTURE'
print -r -- 'fallback-directory-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

env \
  HOME="$HOME_DIR" \
  HETFS_TEST_LOG="$TMP_DIR/fallback-log" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    unset ZDOTDIR

    source "$HETFS_TEST_FILE"

    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  '

[[ "$(cat "$TMP_DIR/fallback-log")" == 'fallback-directory-loaded' ]]

pass 'Zsh modules load from ~/.config/zsh when ZDOTDIR is unset.'

# ---------------------------------------------------------------------------
# Test 13: missing local configuration is skipped silently
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 13: missing local configuration'

create_fixture

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"
    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  ' 2>"$TMP_DIR/local-missing.stderr"

[[ ! -s "$TMP_DIR/local-missing.stderr" ]]

pass 'Missing local.zsh is skipped without diagnostics.'

# ---------------------------------------------------------------------------
# Test 14: local definitions override HETFS definitions
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 14: local configuration precedence'

create_fixture

cat > "$FIXTURE_DIR/aliases.zsh" <<'FIXTURE'
alias hetfs_local_test_alias='hetfs'

hetfs_local_test_function() {
  print -r -- 'hetfs'
}
FIXTURE

cat > "$FIXTURE_DIR/local.zsh" <<'FIXTURE'
alias hetfs_local_test_alias='local'

hetfs_local_test_function() {
  print -r -- 'local'
}
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"

    [[ "$(alias hetfs_local_test_alias)" == *"local"* ]]
    [[ "$(hetfs_local_test_function)" == "local" ]]
  '

pass 'Local aliases and functions override HETFS definitions.'

# ---------------------------------------------------------------------------
# Test 15: local configuration loads after the fallback prompt
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 15: local configuration load order'

create_fixture

cat > "$FIXTURE_DIR/prompt.zsh" <<'FIXTURE'
print -r -- 'prompt-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

cat > "$FIXTURE_DIR/local.zsh" <<'FIXTURE'
[[ "$(tail -n 1 "$HETFS_TEST_LOG")" == 'prompt-loaded' ]] || return 1

print -r -- 'local-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_LOG="$TMP_DIR/local-order.log" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"
    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  '

[[ "$(cat "$TMP_DIR/local-order.log")" == $'prompt-loaded\nlocal-loaded' ]]

pass 'Local configuration loads after the fallback prompt.'

# ---------------------------------------------------------------------------
# Test 16: local configuration failure is reported
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 16: local configuration failure handling'

create_fixture

cat > "$FIXTURE_DIR/local.zsh" <<'FIXTURE'
return 1
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"
    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  ' 2>"$TMP_DIR/local-failure.stderr"

grep -Fq 'local configuration failed:' "$TMP_DIR/local-failure.stderr"
grep -Fq 'local.zsh' "$TMP_DIR/local-failure.stderr"

pass 'Local configuration failures are reported without blocking initialization.'

# ---------------------------------------------------------------------------
# Test 17: local configuration is loaded only once
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 17: local configuration idempotency'

create_fixture

cat > "$FIXTURE_DIR/local.zsh" <<'FIXTURE'
print -r -- 'local-loaded' >> "$HETFS_TEST_LOG"
FIXTURE

env \
  HOME="$HOME_DIR" \
  ZDOTDIR="$FIXTURE_DIR" \
  HETFS_TEST_LOG="$TMP_DIR/local-once.log" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshrc" \
  "$ZSH_BIN" -f -i -c '
    source "$HETFS_TEST_FILE"
    source "$HETFS_TEST_FILE"

    (( ${+_HETFS_ZSHRC_INITIALIZED} ))
  '

[[ "$(wc -l < "$TMP_DIR/local-once.log")" -eq 1 ]]

pass 'Local configuration is loaded only once.'

# ---------------------------------------------------------------------------
# Test 18: relative XDG paths fall back to absolute defaults
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 18: relative XDG paths'

env \
  HOME="$HOME_DIR" \
  PATH="/usr/bin:/bin" \
  XDG_CONFIG_HOME=relative/config \
  XDG_DATA_HOME=relative/data \
  XDG_STATE_HOME=relative/state \
  XDG_CACHE_HOME=relative/cache \
  HETFS_TEST_FILE="$ROOT/zsh/.zshenv" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    [[ "$XDG_CONFIG_HOME" == "$HOME/.config" ]]
    [[ "$XDG_DATA_HOME" == "$HOME/.local/share" ]]
    [[ "$XDG_STATE_HOME" == "$HOME/.local/state" ]]
    [[ "$XDG_CACHE_HOME" == "$HOME/.cache" ]]

    [[ "$ZDOTDIR" == "$HOME/.config/zsh" ]]
  '

pass 'Relative XDG paths fall back to absolute defaults.'

# ---------------------------------------------------------------------------
# Test summary
# ---------------------------------------------------------------------------

printf '\n%s\n' 'All Zsh startup tests passed.'
