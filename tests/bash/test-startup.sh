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

printf '%s\n' 'HETFS Bash startup tests'
printf '%s\n' '========================'

# ---------------------------------------------------------------------------
# Ownership: user precedence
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
# Ownership: HETFS precedence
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
# Ownership: new definitions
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
# Ownership: special alias names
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
# Ownership: invalid precedence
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
# Startup: non-interactive isolation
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
# Startup: disable switch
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
# Startup: interactive initialization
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
# Summary
# ---------------------------------------------------------------------------

printf '\nResults: %d passed, %d failed.\n' \
  "$PASS_COUNT" "$FAIL_COUNT"

if (( FAIL_COUNT > 0 )); then
  exit 1
fi

printf '%s\n' 'All Bash startup tests passed.'
