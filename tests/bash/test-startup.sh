#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
OWNERSHIP="$ROOT/bash/modules/ownership.bash"
BASHRC="$ROOT/bash/.bashrc"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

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

run_bash() {
  local precedence=$1
  shift

  HETFS_CONFIG_PRECEDENCE="$precedence" \
    bash --noprofile --norc -c "$*"
}

prepare_local_config() {
  local_config_home="$TMP_DIR/local-home"
  local_config_dir="$TMP_DIR/local-config"

  mkdir -p \
    "$local_config_home" \
    "$local_config_dir/bash"
}

run_interactive_bash() {
  HOME="$local_config_home" \
    XDG_CONFIG_HOME="$local_config_dir" \
    bash --noprofile --norc -ic "$1"
}

printf '%s\n' 'HETFS Bash startup tests'
printf '%s\n' '========================'

# ---------------------------------------------------------------------------
# Test 1: user precedence
# ---------------------------------------------------------------------------

if run_bash user "
  source '$OWNERSHIP'

  alias hetfs_test_alias='user alias'
  hetfs_test_function() { :; }

  __hetfs_bash_define_alias hetfs_test_alias 'HETFS alias'
  __hetfs_bash_can_define hetfs_test_function

  [[ \$(alias hetfs_test_alias) == *'user alias'* ]]
  [[ \$(declare -F hetfs_test_function) ]]
"; then
  pass 'user precedence preserves existing aliases and functions'
else
  fail 'user precedence preserves existing aliases and functions'
fi

# ---------------------------------------------------------------------------
# Test 2: HETFS precedence
# ---------------------------------------------------------------------------

if run_bash hetfs "
  source '$OWNERSHIP'

  alias hetfs_test_name='user alias'
  hetfs_test_name() { :; }

  __hetfs_bash_define_alias hetfs_test_name 'HETFS alias'

  [[ \$(alias hetfs_test_name) == *'HETFS alias'* ]]
  ! declare -F hetfs_test_name
"; then
  pass 'HETFS precedence replaces conflicting aliases and functions'
else
  fail 'HETFS precedence replaces conflicting aliases and functions'
fi

# ---------------------------------------------------------------------------
# Test 3: new definitions
# ---------------------------------------------------------------------------

if run_bash user "
  source '$OWNERSHIP'

  __hetfs_bash_define_alias hetfs_new_alias 'printf test'

  [[ \$(alias hetfs_new_alias) == *'printf test'* ]]
"; then
  pass 'new aliases are installed when no conflict exists'
else
  fail 'new aliases are installed when no conflict exists'
fi

# ---------------------------------------------------------------------------
# Test 4: special alias names
# ---------------------------------------------------------------------------

if run_bash user "
  source '$OWNERSHIP'

  __hetfs_bash_define_alias .. 'cd ..'
  __hetfs_bash_define_alias ... 'cd ../..'

  [[ \$(alias ..) == *'cd ..'* ]]
  [[ \$(alias ...) == *'cd ../..'* ]]
"; then
  pass 'directory-navigation aliases are accepted'
else
  fail 'directory-navigation aliases are accepted'
fi

# ---------------------------------------------------------------------------
# Test 5: invalid precedence
# ---------------------------------------------------------------------------

if HETFS_CONFIG_PRECEDENCE=invalid \
  bash --noprofile --norc -c "
    source '$OWNERSHIP' 2>'$TMP_DIR/invalid-precedence.log'

    [[ \$__HETFS_BASH_CONFIG_PRECEDENCE == user ]]
  "; then
  if grep -q 'invalid HETFS_CONFIG_PRECEDENCE' \
    "$TMP_DIR/invalid-precedence.log"; then
    pass 'invalid precedence warns and falls back to user'
  else
    fail 'invalid precedence warning is missing'
  fi
else
  fail 'invalid precedence falls back to user'
fi

# ---------------------------------------------------------------------------
# Test 6: non-interactive isolation
# ---------------------------------------------------------------------------

if bash --noprofile --norc -c "
  source '$BASHRC'

  ! declare -F __hetfs_bash_load_module
  ! declare -F __hetfs_bash_load_optional_module
  [[ ! -v __HETFS_BASH_CONFIG_PRECEDENCE ]]
"; then
  pass 'non-interactive shells do not initialize HETFS'
else
  fail 'non-interactive shells do not initialize HETFS'
fi

# ---------------------------------------------------------------------------
# Test 7: disable switch
# ---------------------------------------------------------------------------

if HETFS_BASH_DISABLE=1 \
  bash --noprofile --norc -ic "
    source '$BASHRC'

    ! declare -F __hetfs_bash_load_module
    ! declare -F __hetfs_bash_load_optional_module
    [[ ! -v __HETFS_BASH_CONFIG_PRECEDENCE ]]
  " 2>/dev/null; then
  pass 'disable switch prevents initialization'
else
  fail 'disable switch prevents initialization'
fi

# ---------------------------------------------------------------------------
# Test 8: interactive initialization
# ---------------------------------------------------------------------------

if HOME="$TMP_DIR/home" \
  bash --noprofile --norc -ic "
    source '$BASHRC'

    shopt -q expand_aliases
    [[ \$__HETFS_BASH_CONFIG_PRECEDENCE == user ]]
    ! declare -F __hetfs_bash_load_module
    ! declare -F __hetfs_bash_load_optional_module
  " 2>/dev/null; then
  pass 'interactive startup loads modules and restores alias expansion'
else
  fail 'interactive startup loads modules and restores alias expansion'
fi

# ---------------------------------------------------------------------------
# Test 9: missing local configuration
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 9: missing local configuration'

prepare_local_config

if run_interactive_bash "
  source '$BASHRC'
  [[ \${__HETFS_BASH_PROMPT_INITIALIZED-} == 1 ]]
" 2>"$TMP_DIR/local-missing.stderr"; then
  if grep -Fq '.bashrc: local configuration failed:' \
    "$TMP_DIR/local-missing.stderr"; then
    fail 'missing local.bash produces an unexpected failure diagnostic'
  else
    pass 'missing local.bash is skipped without a failure diagnostic'
  fi
else
  fail 'startup fails when local.bash is missing'
fi

# ---------------------------------------------------------------------------
# Test 10: local definitions override HETFS definitions
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 10: local configuration precedence'

prepare_local_config

cat > "$local_config_dir/bash/local.bash" <<'LOCAL'
alias ..='printf local-alias'

hetfs_local_test_function() {
  printf 'local-function'
}
LOCAL

if HETFS_CONFIG_PRECEDENCE=hetfs \
  run_interactive_bash "
    source '$BASHRC'

    [[ \$(alias ..) == *'printf local-alias'* ]]
    [[ \$(hetfs_local_test_function) == 'local-function' ]]
  " 2>"$TMP_DIR/local-precedence.stderr"; then
  pass 'local aliases and functions remain available after HETFS initialization'
else
  fail 'local aliases and functions override HETFS configuration'
fi

# ---------------------------------------------------------------------------
# Test 11: local configuration loads after the fallback prompt
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 11: local configuration load order'

prepare_local_config

cat > "$local_config_dir/bash/local.bash" <<'LOCAL'
[[ ${__HETFS_BASH_PROMPT_INITIALIZED-} == 1 ]] || return 1

PS1='hetfs-local-prompt'
LOCAL

if run_interactive_bash "
  source '$BASHRC'
  [[ \$PS1 == 'hetfs-local-prompt' ]]
" 2>"$TMP_DIR/local-order.stderr"; then
  pass 'local configuration loads after the fallback prompt'
else
  fail 'local configuration does not load after the fallback prompt'
fi

# ---------------------------------------------------------------------------
# Test 12: local configuration failure handling
# ---------------------------------------------------------------------------

printf '%s\n' 'Test 12: local configuration failure handling'

prepare_local_config

cat > "$local_config_dir/bash/local.bash" <<'LOCAL'
return 1
LOCAL

if run_interactive_bash "
  source '$BASHRC'

  [[ \${__HETFS_BASH_PROMPT_INITIALIZED-} == 1 ]]
  ! declare -F __hetfs_bash_load_module
  ! declare -F __hetfs_bash_load_optional_module
" 2>"$TMP_DIR/local-failure.stderr"; then
  if grep -Fq '.bashrc: local configuration failed:' \
    "$TMP_DIR/local-failure.stderr"; then
    pass 'local configuration failures are reported without blocking startup'
  else
    fail 'local configuration failure diagnostic is missing'
  fi
else
  fail 'local configuration failure blocks startup or prevents cleanup'
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------

printf '\nResults: %d passed, %d failed.\n' \
  "$PASS_COUNT" "$FAIL_COUNT"

if (( FAIL_COUNT > 0 )); then
  exit 1
fi

printf '%s\n' 'All Bash startup tests passed.'
