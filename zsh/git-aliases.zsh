
#!/usr/bin/env zsh

# HETFS Shell Config
# Git global aliases
#
# Usage:
#   zsh git-aliases.zsh
#   zsh git-aliases.zsh --check-only
#   zsh git-aliases.zsh --quiet
#   zsh git-aliases.zsh --help

emulate -LR zsh

setopt PIPE_FAIL

readonly SCRIPT_NAME="${0:t}"

typeset CHECK_ONLY=false
typeset QUIET=false

typeset -a LEGACY_ALIASES
typeset -a ALIAS_KEYS
typeset -a ALIAS_VALUES

LEGACY_ALIASES=(
  cleaner
  cleanest
  cleanout
  pruner
  optimizer
  panic
  expunge
  reincarnate
  unpublish
  track-all-remote-branches
  commit-is-merge
  exec
)

# Keep keys and values in matching order.
# Git aliases are global Git configuration, not Zsh aliases.

ALIAS_KEYS=(
  a aa ap au s ss ssb st c cm
  b bv bra bm bnm bed bsd cob current default
  co cog cong
  ca cam cane caa caam caane ci
  cp cpa cpc cpn cpnx
  d dd dc ds dwd
  f fa fav fap
  g gg gn
  l lo lor lp lfp lto lg ll heads
  ls lsd lsfn lsio
  m ma mc mncnf
  p pf pr prp
  put publish
  rb rba rbc rbs rbi rbiu
  rl
  rr rrs rru rrp
  rv rvnc
  sb sbdo sbto
  sm smi sma sms smu smui smuir
  wip unwip snapshot stashes
  uncommit unadd undo
  top chart summary aliases tags upstream-branch inbound outbound
  last-tag last-tagged refs-by-date
  get fixup assume unassume ours theirs
  clean-preview clean-ignored-preview clean-all-preview
  graph orphans whatchanged whatis
)

# Alias definitions are intentionally kept explicit.
# These values must match the PowerShell implementation.

ALIAS_VALUES=(
  "add"
  "add --all"
  "add --patch"
  "add --update"
  "status --short"
  "status --short --branch"
  "status --short --branch"
  "status"
  "commit"
  "commit -m"

  "branch"
  "branch -vv"
  "branch --all"
  "branch --move"
  "branch --no-track"
  "branch --edit-description"
  "branch --set-upstream-to"
  "switch --create"
  "branch --show-current"
  "symbolic-ref refs/remotes/origin/HEAD"

  "checkout"
  "checkout --guess"
  "checkout --no-guess"

  "commit --amend"
  "commit --amend --message"
  "commit --amend --no-edit"
  "commit --all --amend"
  "commit --all --amend --message"
  "commit --all --amend --no-edit"
  "commit --interactive"

  "cherry-pick"
  "cherry-pick --abort"
  "cherry-pick --continue"
  "cherry-pick --no-commit"
  "cherry-pick --no-commit --no-edit"

  "diff"
  "diff --cached"
  "diff --check"
  "diff --stat"
  "diff --word-diff"

  "fetch"
  "fetch --all"
  "fetch --all --verbose"
  "fetch --all --prune"

  "grep"
  "grep --break --heading"
  "grep --line-number"

  "log --oneline --decorate"
  "log --oneline"
  "log --oneline --reverse"
  "log --patch"
  "log --follow --patch"
  "log --all --graph --decorate --oneline"
  "log --graph --decorate --oneline"
  "log --all --graph --decorate --oneline --simplify-by-decoration"
  "log --branches --remotes --tags --oneline"

  "ls-files"
  "ls-files --stage"
  "ls-files --others --exclude-standard"
  "ls-files --others --ignored --exclude-standard"

  "merge"
  "merge --abort"
  "merge --continue"
  "merge --no-commit --no-ff"

  "pull"
  "pull --ff-only"
  "pull --rebase"
  "pull --rebase --prune"

  "push"
  "push --set-upstream origin HEAD"

  "rebase"
  "rebase --abort"
  "rebase --continue"
  "rebase --skip"
  "rebase --interactive"
  "rebase --interactive --autosquash"

  "reflog"

  "remote"
  "remote --verbose"
  "remote update"
  "remote prune"

  "revert"
  "revert --no-commit"

  "show-branch"
  "show-branch --topics"
  "show-branch --topo-order"

  "submodule"
  "submodule init"
  "submodule add"
  "submodule status"
  "submodule update"
  "submodule update --init"
  "submodule update --init --recursive"

  "commit --all --message WIP"
  "reset --soft HEAD~1"
  "stash push --include-untracked"
  "stash list"

  "reset --soft HEAD~1"
  "reset"
  "reset --hard"

  "rev-parse --show-toplevel"
  "shortlog --graph --all"
  "status --short --branch"
  "!git config --get-regexp '^alias\\.'"
  "tag --list"
  "rev-parse --abbrev-ref --symbolic-full-name @{upstream}"
  "log @{upstream}..HEAD --oneline"
  "log HEAD..@{upstream} --oneline"
  "describe --tags --abbrev=0"
  "log --tags --simplify-by-decoration --pretty=format:'%ai %d'"
  "for-each-ref --sort=-committerdate refs/"

  "pull --all"
  "commit --fixup"
  "update-index --assume-unchanged"
  "update-index --no-assume-unchanged"
  "checkout --ours"
  "checkout --theirs"

  "clean -nd"
  "clean -ndx"
  "clean -ndff"

  "log --graph --all --decorate --oneline"
  "branch --merged"
  "log --all --oneline --name-status"
  "show --no-patch --format='%h %s'"
)

function print_info() {
  (( QUIET )) && return 0
  print -r -- "$*"
}

function print_error() {
  print -u2 -r -- "ERROR: $*"
}

function usage() {
  cat <<'EOF'
HETFS Git Global Aliases

Usage:
  zsh git-aliases.zsh [options]

Options:
  --check-only  Verify aliases without changing Git configuration.
  --quiet       Suppress informational output.
  --help        Show this help message.

This script:
  - Configures Git global aliases.
  - Removes explicitly deprecated global aliases.
  - Does not modify repository-local configuration.
  - Does not install Git.
EOF
}

function parse_args() {
  while (( $# )); do
    case "$1" in
      --check-only)
        CHECK_ONLY=true
        ;;
      --quiet)
        QUIET=true
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      *)
        print_error "Unknown option: $1"
        usage >&2
        exit 2
        ;;
    esac
    shift
  done
}

function require_git() {
  if ! (( $+commands[git] )); then
    print_error "Git was not found in PATH."
    return 1
  fi
}

function get_global_alias() {
  local key="$1"
  local value

  if value="$(git config --global --get "alias.${key}" 2>/dev/null)"; then
    print -r -- "$value"
    return 0
  fi

  return 1
}

function verify_aliases() {
  local failures=0
  local index
  local key
  local expected
  local actual

  print_info "Checking Git global aliases..."

  if (( ${#ALIAS_KEYS} != ${#ALIAS_VALUES} )); then
    print_error "Alias key/value count mismatch."
    return 1
  fi

  for (( index = 1; index <= ${#ALIAS_KEYS}; index++ )); do
    key="${ALIAS_KEYS[index]}"
    expected="${ALIAS_VALUES[index]}"

    if actual="$(get_global_alias "$key")"; then
      if [[ "$actual" != "$expected" ]]; then
        print_error "Mismatch: alias.${key}"
        (( failures += 1 ))
      fi
    else
      print_error "Missing: alias.${key}"
      (( failures += 1 ))
    fi
  done

  for key in "${LEGACY_ALIASES[@]}"; do
    if get_global_alias "$key" >/dev/null; then
      print_error "Deprecated alias still exists: alias.${key}"
      (( failures += 1 ))
    fi
  done

  if (( failures > 0 )); then
    print_error "Verification failed: ${failures} issue(s)."
    return 1
  fi

  print_info "All Git global aliases verified."
  return 0
}

function configure_aliases() {
  local index
  local key
  local value

  print_info "Configuring Git global aliases..."

  for (( index = 1; index <= ${#ALIAS_KEYS}; index++ )); do
    key="${ALIAS_KEYS[index]}"
    value="${ALIAS_VALUES[index]}"

    if ! git config --global --replace-all "alias.${key}" "$value"; then
      print_error "Failed to configure alias.${key}"
      return 1
    fi
  done

  print_info "Removing deprecated Git global aliases..."

  for key in "${LEGACY_ALIASES[@]}"; do
    # Git returns a non-zero status when the key does not exist.
    # That is expected during cleanup.
    git config --global --unset-all "alias.${key}" 2>/dev/null || true
  done
}

function main() {
  parse_args "$@"

  require_git || return 1

  if (( CHECK_ONLY )); then
    verify_aliases
    return $?
  fi

  configure_aliases || return 1
  verify_aliases
}

main "$@"
