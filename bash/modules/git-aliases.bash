# shellcheck shell=bash
# =============================================================================
# git-aliases.bash
#
# SPDX-License-Identifier: MIT
#
# Git-specific interactive Bash aliases.
#
# This module does not modify Git configuration.
# =============================================================================

# --- Git availability --------------------------------------------------------

command -v git >/dev/null 2>&1 || return 0

# --- Ownership and idempotency -----------------------------------------------

[[ -n ${__HETFS_GIT_ALIASES_LOADED-} ]] && return 0
__HETFS_GIT_ALIASES_LOADED=1

# ============================================================
# Basic operations
# ============================================================

__hetfs_bash_define_alias a 'git add'
__hetfs_bash_define_alias aa 'git add --all'
__hetfs_bash_define_alias ap 'git add --patch'
__hetfs_bash_define_alias au 'git add --update'
__hetfs_bash_define_alias s 'git status -sb'
__hetfs_bash_define_alias ss 'git status --short'
__hetfs_bash_define_alias ssb 'git status --short --branch'
__hetfs_bash_define_alias st 'git status'
__hetfs_bash_define_alias c 'git commit'
__hetfs_bash_define_alias cm 'git commit --message'

# ============================================================
# Branch operations
# ============================================================

__hetfs_bash_define_alias b 'git branch'
__hetfs_bash_define_alias bv 'git branch -v'
__hetfs_bash_define_alias bra 'git branch -a'
__hetfs_bash_define_alias bm 'git branch --merged'
__hetfs_bash_define_alias bnm 'git branch --no-merged'
__hetfs_bash_define_alias bed 'git branch --edit-description'
__hetfs_bash_define_alias bsd 'git branch --show-current'
__hetfs_bash_define_alias cob 'git checkout -b'
__hetfs_bash_define_alias current 'git symbolic-ref --short HEAD'
__hetfs_bash_define_alias default 'git symbolic-ref --short refs/remotes/origin/HEAD'

# ============================================================
# Checkout operations
# ============================================================

__hetfs_bash_define_alias co 'git checkout'
__hetfs_bash_define_alias cog 'git checkout --guess'
__hetfs_bash_define_alias cong 'git checkout --no-guess'

# ============================================================
# Commit operations
# ============================================================

__hetfs_bash_define_alias ca 'git commit --amend'
__hetfs_bash_define_alias cam 'git commit --amend --message'
__hetfs_bash_define_alias cane 'git commit --amend --no-edit'
__hetfs_bash_define_alias caa 'git commit --amend --all'
__hetfs_bash_define_alias caam 'git commit --amend --all --message'
__hetfs_bash_define_alias caane 'git commit --amend --all --no-edit'
__hetfs_bash_define_alias ci 'git commit --interactive'

# ============================================================
# Cherry-pick operations
# ============================================================

__hetfs_bash_define_alias gcherry 'git cherry-pick'
__hetfs_bash_define_alias cpa 'git cherry-pick --abort'
__hetfs_bash_define_alias cpc 'git cherry-pick --continue'
__hetfs_bash_define_alias cpn 'git cherry-pick --no-commit'
__hetfs_bash_define_alias cpnx 'git cherry-pick --no-commit -x'

# ============================================================
# Diff operations
# ============================================================

__hetfs_bash_define_alias gd 'git diff'
__hetfs_bash_define_alias dd 'git diff'
__hetfs_bash_define_alias gdc 'git diff --cached'
__hetfs_bash_define_alias ds 'git diff --staged'
__hetfs_bash_define_alias dwd 'git diff --word-diff'

# ============================================================
# Fetch operations
# ============================================================

__hetfs_bash_define_alias f 'git fetch'
__hetfs_bash_define_alias fa 'git fetch --all'
__hetfs_bash_define_alias fav 'git fetch --all --verbose'
__hetfs_bash_define_alias fap 'git fetch --all --prune'

# ============================================================
# Grep operations
# ============================================================

__hetfs_bash_define_alias g 'git grep'
__hetfs_bash_define_alias gg 'git grep'
__hetfs_bash_define_alias gn 'git grep -n'

# ============================================================
# Log operations
# ============================================================

# Keep l and ll available for directory-listing tools.

__hetfs_bash_define_alias gl 'git log'
__hetfs_bash_define_alias lo 'git log --oneline'
__hetfs_bash_define_alias lor 'git log --oneline --reverse'
__hetfs_bash_define_alias lp 'git log --patch'
__hetfs_bash_define_alias lfp 'git log --first-parent'
__hetfs_bash_define_alias lto 'git log --topo-order'

__hetfs_bash_define_alias lg "git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"

__hetfs_bash_define_alias gll "git log --graph --decorate --pretty=format:'%C(yellow)%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'"

__hetfs_bash_define_alias heads 'git log --oneline --decorate'

# ============================================================
# File operations
# ============================================================

__hetfs_bash_define_alias glsd 'git ls-files --debug'
__hetfs_bash_define_alias lsfn 'git ls-files --full-name'
__hetfs_bash_define_alias lsio 'git ls-files --ignored --others --exclude-standard'

# ============================================================
# Merge operations
# ============================================================

__hetfs_bash_define_alias m 'git merge'
__hetfs_bash_define_alias ma 'git merge --abort'
__hetfs_bash_define_alias mc 'git merge --continue'
__hetfs_bash_define_alias mncnf 'git merge --no-commit --no-ff'

# ============================================================
# Pull operations
# ============================================================

__hetfs_bash_define_alias p 'git pull'
__hetfs_bash_define_alias pf 'git pull --ff-only'
__hetfs_bash_define_alias pr 'git pull --rebase'
__hetfs_bash_define_alias prp 'git pull --rebase=merges'

# ============================================================
# Push operations
# ============================================================

__hetfs_bash_define_alias put 'git push'
__hetfs_bash_define_alias publish 'git push --set-upstream origin HEAD'

# ============================================================
# Rebase operations
# ============================================================

__hetfs_bash_define_alias rb 'git rebase'
__hetfs_bash_define_alias rba 'git rebase --abort'
__hetfs_bash_define_alias rbc 'git rebase --continue'
__hetfs_bash_define_alias rbs 'git rebase --skip'
__hetfs_bash_define_alias rbi 'git rebase --interactive'
__hetfs_bash_define_alias rbiu 'git rebase --interactive @{upstream}'

# ============================================================
# Reflog operations
# ============================================================

__hetfs_bash_define_alias rl 'git reflog'

# ============================================================
# Remote operations
# ============================================================

__hetfs_bash_define_alias rr 'git remote'
__hetfs_bash_define_alias rrs 'git remote show'
__hetfs_bash_define_alias rru 'git remote update'
__hetfs_bash_define_alias rrp 'git remote prune'

# ============================================================
# Revert operations
# ============================================================

__hetfs_bash_define_alias rv 'git revert'
__hetfs_bash_define_alias rvnc 'git revert --no-commit'

# ============================================================
# Show branch
# ============================================================

__hetfs_bash_define_alias sb 'git show-branch'
__hetfs_bash_define_alias sbdo 'git show-branch --date-order'
__hetfs_bash_define_alias sbto 'git show-branch --topo-order'

# ============================================================
# Submodules
# ============================================================

__hetfs_bash_define_alias sm 'git submodule'
__hetfs_bash_define_alias smi 'git submodule init'
__hetfs_bash_define_alias sma 'git submodule add'
__hetfs_bash_define_alias sms 'git submodule sync'
__hetfs_bash_define_alias smu 'git submodule update'
__hetfs_bash_define_alias smui 'git submodule update --init'
__hetfs_bash_define_alias smuir 'git submodule update --init --recursive'

# ============================================================
# Stash operations
# ============================================================

__hetfs_bash_define_alias wip 'git stash push --include-untracked -m wip'
__hetfs_bash_define_alias unwip 'git stash pop'
__hetfs_bash_define_alias snapshot 'git stash push -m snapshot'
__hetfs_bash_define_alias stashes 'git stash list'

# ============================================================
# Undo operations
# ============================================================

__hetfs_bash_define_alias uncommit 'git reset --soft HEAD~1'
__hetfs_bash_define_alias unadd 'git reset HEAD'
__hetfs_bash_define_alias undo 'git reset --soft HEAD~1'

# ============================================================
# Repository information
# ============================================================

__hetfs_bash_define_alias chart 'git shortlog -sn'
__hetfs_bash_define_alias summary 'git shortlog -sne'
__hetfs_bash_define_alias aliases "git config --get-regexp '^alias\.'"
__hetfs_bash_define_alias tags 'git tag --list'

__hetfs_bash_define_alias upstream-branch 'git rev-parse --abbrev-ref --symbolic-full-name "@{upstream}"'
__hetfs_bash_define_alias inbound 'git log .."@{upstream}"'
__hetfs_bash_define_alias outbound 'git log "@{upstream}"..'
__hetfs_bash_define_alias last-tag 'git describe --tags --abbrev=0'
__hetfs_bash_define_alias last-tagged 'git describe --tags --abbrev=0 --always'
__hetfs_bash_define_alias refs-by-date "git for-each-ref --sort=-committerdate --format='%(refname:short)'"

# ============================================================
# Workflow operations
# ============================================================

__hetfs_bash_define_alias get 'git pull --ff-only'
__hetfs_bash_define_alias fixup 'git commit --fixup'
__hetfs_bash_define_alias assume 'git update-index --assume-unchanged'
__hetfs_bash_define_alias unassume 'git update-index --no-assume-unchanged'
__hetfs_bash_define_alias ours 'git checkout --ours --'
__hetfs_bash_define_alias theirs 'git checkout --theirs --'

# ============================================================
# Safe cleanup previews
# ============================================================

__hetfs_bash_define_alias clean-preview 'git clean --dry-run'
__hetfs_bash_define_alias clean-ignored-preview 'git clean --dry-run -X'
__hetfs_bash_define_alias clean-all-preview 'git clean --dry-run -x'

# ============================================================
# Graph and history
# ============================================================

__hetfs_bash_define_alias graph 'git log --graph --oneline --decorate --all'
__hetfs_bash_define_alias orphans 'git fsck --unreachable'
__hetfs_bash_define_alias whatchanged 'git whatchanged'
__hetfs_bash_define_alias whatis 'git show --name-status'
