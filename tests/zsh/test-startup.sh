# ---------------------------------------------------------------------------
# Test 3: preserve explicit XDG values and ZDOTDIR
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 3: preserve explicit XDG values and ZDOTDIR'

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

    assert_equal "PATH" "$PATH" "/usr/bin:/bin"
  '

pass 'Explicit XDG values and ZDOTDIR are preserved.'
