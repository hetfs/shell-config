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
