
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

# ============================================================
# Basic operations
# ============================================================

alias a='git add'
alias aa='git add --all'
alias ap='git add --patch'
alias au='git add --update'
alias s='git status -sb'
alias ss='git status --short'
alias ssb='git status --short --branch'
alias st='git status'
alias c='git commit'
alias cm='git commit --message'

# ============================================================
# Branch operations
# ============================================================

alias b='git branch'
alias bv='git branch -v'
alias bra='git branch -a'
alias bm='git branch --merged'
alias bnm='git branch --no-merged'
alias bed='git branch --edit-description'
alias bsd='git branch --show-current'
alias cob='git checkout -b'
alias current='git symbolic-ref --short HEAD'
alias default='git symbolic-ref --short refs/remotes/origin/HEAD'

# ============================================================
# Checkout operations
# ============================================================

alias co='git checkout'
alias cog='git checkout --guess'
alias cong='git checkout --no-guess'

# ============================================================
# Commit operations
# ============================================================

alias ca='git commit --amend'
alias cam='git commit --amend --message'
alias cane='git commit --amend --no-edit'
alias caa='git commit --amend --all'
alias caam='git commit --amend --all --message'
alias caane='git commit --amend --all --no-edit'
alias ci='git commit --interactive'

# ============================================================
# Cherry-pick operations
# ============================================================

alias gcherry='git cherry-pick'
alias cpa='git cherry-pick --abort'
alias cpc='git cherry-pick --continue'
alias cpn='git cherry-pick --no-commit'
alias cpnx='git cherry-pick --no-commit -x'

# ============================================================
# Diff operations
# ============================================================

alias gd='git diff'
alias dd='git diff'
alias gdc='git diff --cached'
alias ds='git diff --staged'
alias dwd='git diff --word-diff'

# ============================================================
# Fetch operations
# ============================================================

alias f='git fetch'
alias fa='git fetch --all'
alias fav='git fetch --all --verbose'
alias fap='git fetch --all --prune'

# ============================================================
# Grep operations
# ============================================================

alias g='git grep'
alias gg='git grep'
alias gn='git grep -n'

# ============================================================
# Log operations
# ============================================================

# Keep l and ll available for directory-listing tools.

alias gl='git log'
alias lo='git log --oneline'
alias lor='git log --oneline --reverse'
alias lp='git log --patch'
alias lfp='git log --first-parent'
alias lto='git log --topo-order'

alias lg="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"

alias gll="git log --graph --decorate --pretty=format:'%C(yellow)%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset'"

alias heads='git log --oneline --decorate'

# ============================================================
# File operations
# ============================================================

alias glsd='git ls-files --debug'
alias lsfn='git ls-files --full-name'
alias lsio='git ls-files --ignored --others --exclude-standard'

# ============================================================
# Merge operations
# ============================================================

alias m='git merge'
alias ma='git merge --abort'
alias mc='git merge --continue'
alias mncnf='git merge --no-commit --no-ff'

# ============================================================
# Pull operations
# ============================================================

alias p='git pull'
alias pf='git pull --ff-only'
alias pr='git pull --rebase'
alias prp='git pull --rebase=merges'

# ============================================================
# Push operations
# ============================================================

alias put='git push'
alias publish='git push --set-upstream origin HEAD'

# ============================================================
# Rebase operations
# ============================================================

alias rb='git rebase'
alias rba='git rebase --abort'
alias rbc='git rebase --continue'
alias rbs='git rebase --skip'
alias rbi='git rebase --interactive'
alias rbiu='git rebase --interactive @{upstream}'

# ============================================================
# Reflog operations
# ============================================================

alias rl='git reflog'

# ============================================================
# Remote operations
# ============================================================

alias rr='git remote'
alias rrs='git remote show'
alias rru='git remote update'
alias rrp='git remote prune'

# ============================================================
# Revert operations
# ============================================================

alias rv='git revert'
alias rvnc='git revert --no-commit'

# ============================================================
# Show branch
# ============================================================

alias sb='git show-branch'
alias sbdo='git show-branch --date-order'
alias sbto='git show-branch --topo-order'

# ============================================================
# Submodules
# ============================================================

alias sm='git submodule'
alias smi='git submodule init'
alias sma='git submodule add'
alias sms='git submodule sync'
alias smu='git submodule update'
alias smui='git submodule update --init'
alias smuir='git submodule update --init --recursive'

# ============================================================
# Stash operations
# ============================================================

alias wip='git stash push --include-untracked -m wip'
alias unwip='git stash pop'
alias snapshot='git stash push -m snapshot'
alias stashes='git stash list'

# ============================================================
# Undo operations
# ============================================================

alias uncommit='git reset --soft HEAD~1'
alias unadd='git reset HEAD'
alias undo='git reset --soft HEAD~1'

# ============================================================
# Repository information
# ============================================================

alias chart='git shortlog -sn'
alias summary='git shortlog -sne'
alias aliases="git config --get-regexp '^alias\.'"
alias tags='git tag --list'

alias upstream-branch='git rev-parse --abbrev-ref --symbolic-full-name "@{upstream}"'
alias inbound='git log .."@{upstream}"'
alias outbound='git log "@{upstream}"..'
alias last-tag='git describe --tags --abbrev=0'
alias last-tagged='git describe --tags --abbrev=0 --always'
alias refs-by-date="git for-each-ref --sort=-committerdate --format='%(refname:short)'"

# ============================================================
# Workflow operations
# ============================================================

alias get='git pull --ff-only'
alias fixup='git commit --fixup'
alias assume='git update-index --assume-unchanged'
alias unassume='git update-index --no-assume-unchanged'
alias ours='git checkout --ours --'
alias theirs='git checkout --theirs --'

# ============================================================
# Safe cleanup previews
# ============================================================

alias clean-preview='git clean --dry-run'
alias clean-ignored-preview='git clean --dry-run -X'
alias clean-all-preview='git clean --dry-run -x'

# ============================================================
# Graph and history
# ============================================================

alias graph='git log --graph --oneline --decorate --all'
alias orphans='git fsck --unreachable'
alias whatchanged='git whatchanged'
alias whatis='git show --name-status'
