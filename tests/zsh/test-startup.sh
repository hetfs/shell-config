# ---------------------------------------------------------------------------
# Test 3: preserve explicit XDG values and ZDOTDIR
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 3: preserve existing XDG values and ZDOTDIR'

env \
  HOME="$HOME_DIR" \
  XDG_CONFIG_HOME="$TMP_DIR/custom-config" \
  XDG_CACHE_HOME="$TMP_DIR/custom-cache" \
  XDG_DATA_HOME="$TMP_DIR/custom-data" \
  XDG_STATE_HOME="$TMP_DIR/custom-state" \
  ZDOTDIR="$TMP_DIR/custom-zsh" \
  PATH="$HOME_DIR/.local/bin:/usr/bin:/bin" \
  HETFS_TEST_FILE="$ROOT/zsh/.zshenv" \
  "$ZSH_BIN" -f -c '
    source "$HETFS_TEST_FILE"

    [[ "$XDG_CONFIG_HOME" == "'"$TMP_DIR"'/custom-config" ]]
    [[ "$XDG_CACHE_HOME" == "'"$TMP_DIR"'/custom-cache" ]]
    [[ "$XDG_DATA_HOME" == "'"$TMP_DIR"'/custom-data" ]]
    [[ "$XDG_STATE_HOME" == "'"$TMP_DIR"'/custom-state" ]]
    [[ "$ZDOTDIR" == "'"$TMP_DIR"'/custom-zsh" ]]
    [[ "$PATH" == "$HOME/.local/bin:/usr/bin:/bin" ]]
  '

pass 'Explicit XDG values and ZDOTDIR are preserved.'
