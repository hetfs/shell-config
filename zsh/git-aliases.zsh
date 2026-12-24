# HETFS Shell Config — Git aliases.
# SPDX-License-Identifier: MIT
#
# Git-specific interactive Zsh aliases.
#
# This module does not modify Git configuration.

# ---------------------------------------------------------------------------
# Git availability
# ---------------------------------------------------------------------------

(( $+commands[git] )) || return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

(( ${+_HETFS_ZSH_GIT_ALIASES_INITIALIZED} )) && return 0

# ---------------------------------------------------------------------------
# Configuration precedence
# ---------------------------------------------------------------------------
#
# user (default):
#   Preserve existing user aliases and functions.
#
# hetfs:
#   HETFS definitions take precedence over conflicting aliases and functions.
#
# Invalid values:
#   Warn and fall back to user precedence.
#
# External executables do not participate in ownership decisions.

() {
  local precedence="${HETFS_CONFIG_PRECEDENCE:-user}"
  local name
  local definition

  case "$precedence" in
    user|hetfs)
      ;;
    *)
      print -u2 -- \
        "HETFS Zsh: invalid HETFS_CONFIG_PRECEDENCE '${precedence}'; using 'user'."
      precedence=user
      ;;
  esac

  # -------------------------------------------------------------------------
  # Git alias definitions
  # -------------------------------------------------------------------------
  #
  # Keep this collection aligned with bash/modules/git-aliases.bash.
  #
  # The associative array provides a single definition source and avoids
  # introducing a global helper function.

  local -A git_aliases=(
    # Basic operations
    a 'git add'
    aa 'git add --all'
    ap 'git add --patch'
    au 'git add --update'
    s 'git status -sb'
    ss 'git status --short'
    ssb 'git status --short --branch'
    st 'git status'
    c 'git commit'
    cm 'git commit --message'

    # Branch operations
    b 'git branch'
    bv 'git branch -v'
    bra 'git branch -a'
    bm 'git branch --merged'
    bnm 'git branch --no-merged'
    bed 'git branch --edit-description'
    bsd 'git branch --show-current'
    cob 'git checkout -b'
    current 'git symbolic-ref --short HEAD'
    default 'git symbolic-ref --short refs/remotes/origin/HEAD'

    # Checkout operations
    co 'git checkout'
    cog 'git checkout --guess'
    cong 'git checkout --no-guess'

    # Commit operations
    ca 'git commit --amend'
    cam 'git commit --amend --message'
    cane 'git commit --amend --no-edit'
    caa 'git commit --amend --all'
    caam 'git commit --amend --all --message'
    caane 'git commit --amend --all --no-edit'
    ci 'git commit --interactive'

    # Cherry-pick operations
    gcherry 'git cherry-pick'
    cpa 'git cherry-pick --abort'
    cpc 'git cherry-pick --continue'
    cpn 'git cherry-pick --no-commit'
    cpnx 'git cherry-pick --no-commit -x'

    # Diff operations
    gd 'git diff'
    dd 'git diff'
    gdc 'git diff --cached'
    ds 'git diff --staged'
    dwd 'git diff --word-diff'

    # Fetch operations
    f 'git fetch'
    fa 'git fetch --all'
    fav 'git fetch --all --verbose'
    fap 'git fetch --all --prune'

    # Grep operations
    g 'git grep'
    gg 'git grep'
    gn 'git grep -n'

    # Log operations
    # Keep l and ll available for directory-listing tools.
    gl 'git log'
    lo 'git log --oneline'
    lor 'git log --oneline --reverse'
    lp 'git log --patch'
    lfp 'git log --first-parent'
    lto 'git log --topo-order'

    lg "git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"

    gll "git log --graph --decorate --pretty=format:'%C(yellow)%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'"

    heads 'git log --oneline --decorate'

    # File operations
    glsd 'git ls-files --debug'
    lsfn 'git ls-files --full-name'
    lsio 'git ls-files --ignored --others --exclude-standard'

    # Merge operations
    m 'git merge'
    ma 'git merge --abort'
    mc 'git merge --continue'
    mncnf 'git merge --no-commit --no-ff'

    # Pull operations
    p 'git pull'
    pf 'git pull --ff-only'
    pr 'git pull --rebase'
    prp 'git pull --rebase=merges'

    # Push operations
    put 'git push'
    publish 'git push --set-upstream origin HEAD'

    # Rebase operations
    rb 'git rebase'
    rba 'git rebase --abort'
    rbc 'git rebase --continue'
    rbs 'git rebase --skip'
    rbi 'git rebase --interactive'
    rbiu 'git rebase --interactive @{upstream}'

    # Reflog operations
    rl 'git reflog'

    # Remote operations
    rr 'git remote'
    rrs 'git remote show'
    rru 'git remote update'
    rrp 'git remote prune'

    # Revert operations
    rv 'git revert'
    rvnc 'git revert --no-commit'

    # Show branch
    sb 'git show-branch'
    sbdo 'git show-branch --date-order'
    sbto 'git show-branch --topo-order'

    # Submodules
    sm 'git submodule'
    smi 'git submodule init'
    sma 'git submodule add'
    sms 'git submodule sync'
    smu 'git submodule update'
    smui 'git submodule update --init'
    smuir 'git submodule update --init --recursive'

    # Stash operations
    wip 'git stash push --include-untracked -m wip'
    unwip 'git stash pop'
    snapshot 'git stash push -m snapshot'
    stashes 'git stash list'

    # Undo operations
    uncommit 'git reset --soft HEAD~1'
    unadd 'git reset HEAD'
    undo 'git reset --soft HEAD~1'

    # Repository information
    chart 'git shortlog -sn'
    summary 'git shortlog -sne'
    aliases "git config --get-regexp '^alias\.'"
    tags 'git tag --list'

    upstream-branch 'git rev-parse --abbrev-ref --symbolic-full-name "@{upstream}"'
    inbound 'git log .."@{upstream}"'
    outbound 'git log "@{upstream}"..'
    last-tag 'git describe --tags --abbrev=0'
    last-tagged 'git describe --tags --abbrev=0 --always'
    refs-by-date "git for-each-ref --sort=-committerdate --format='%(refname:short)'"

    # Workflow operations
    get 'git pull --ff-only'
    fixup 'git commit --fixup'
    assume 'git update-index --assume-unchanged'
    unassume 'git update-index --no-assume-unchanged'
    ours 'git checkout --ours --'
    theirs 'git checkout --theirs --'

    # Safe cleanup previews
    clean-preview 'git clean --dry-run'
    clean-ignored-preview 'git clean --dry-run -X'
    clean-all-preview 'git clean --dry-run -x'

    # Graph and history
    graph 'git log --graph --oneline --decorate --all'
    orphans 'git fsck --unreachable'
    whatchanged 'git whatchanged'
    whatis 'git show --name-status'
  )

  # -------------------------------------------------------------------------
  # Apply ownership policy
  # -------------------------------------------------------------------------

  for name in ${(k)git_aliases}; do
    definition="${git_aliases[$name]}"

    if [[ "$precedence" == hetfs ]]; then
      unalias "$name" 2>/dev/null
      unfunction "$name" 2>/dev/null
    fi

    if (( ! $+aliases[$name] && ! $+functions[$name] )); then
      alias "${name}=${definition}"
    fi
  done

  # -------------------------------------------------------------------------
  # Completion marker
  # -------------------------------------------------------------------------
  #
  # Set only after all definitions have been processed.

  typeset -g _HETFS_ZSH_GIT_ALIASES_INITIALIZED=1
}
