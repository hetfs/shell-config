# Bash and Zsh Feature Parity

**Project:** HETFS Shell Config · **Status:** In progress · **Scope:** Bash, Zsh

## 1. Purpose

This document tracks features, behavioral differences, missing functionality, test coverage, and release validation for the Bash and Zsh configurations.

Parity means consistent, documented behavior where equivalence is intended. It does not require identical code, option names, or startup mechanisms.

This document describes the checked-in repository. Proposed or uncommitted work MUST NOT be recorded as implemented.

## 2. Principles

- Each shell MUST use its native syntax and startup mechanisms.
- Equivalent functionality SHOULD behave predictably in both.
- Differences MUST be documented. A native difference is not automatically a defect.
- Each shell MUST have independent syntax and runtime tests.
- Optional integrations MUST detect their executable, honor disable controls, follow the ownership policy, and fail without breaking startup unnecessarily.
- Startup MUST NOT install software, download files, or modify external application configuration.
- Features SHOULD NOT be added only for symmetry.
- Implementation, test coverage, and release readiness MUST be tracked separately.

## 3. Status Labels

| Status | Meaning |
|---|---|
| Implemented | Exists in the checked-in source. |
| Partial | Exists, but behavior or coverage is incomplete. |
| Gap | Missing from one shell, with no accepted decision to exclude it. |
| Intentional | The shells differ by design. |
| Untested | Source exists, but tests have not established its behavior. |
| Pending | Implementation, testing, or review remains. |
| Blocked | A known defect prevents validation or release. |

A feature can be both implemented and untested. The status column shows the most important qualification.

## 4. Parity Matrix

### 4.1 Startup and initialization

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Interactive entry point | `bash/.bashrc` | `zsh/.zshrc` | Intentional |
| Non-interactive environment | `.bashrc` returns early | `.zshenv` | Intentional |
| Disable control | `HETFS_BASH_DISABLE` | `HETFS_ZSH_DISABLE` | Implemented |
| Legacy disable control | `BASHRC_DISABLE` | None | Intentional |
| Required and optional loaders | Dedicated | Dedicated | Implemented |
| Module failure reporting | Yes | Yes | Implemented |
| Whole-startup repeat guard | None | `_HETFS_ZSHRC_INITIALIZED` | Partial |
| Module repeat guards | Varies | Varies | Partial |
| Local user override | `local.bash` | None | Gap |
| Startup test suite | `test-startup.sh` | `test-startup.sh` | Partial |
| Additional integration tests | SSH wrapper | None | Partial |

Bash loads `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash` after HETFS modules, so user definitions take precedence.

### 4.2 Environment and platform

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| XDG defaults (config, data, cache, state) | `environment.bash` | `.zshenv` | Implemented |
| Preserve existing XDG values | Yes | Yes, when absolute | Implemented |
| User binary directory | `path.bash` | `.zshenv` | Implemented |
| Duplicate `PATH` prevention | `path.bash` | `.zshenv` | Implemented |
| Homebrew discovery | `path.bash` | None | Gap |
| OS, WSL, MSYS, Cygwin detection | `platform.bash` | None | Gap |

Bash exposes `HETFS_OS` and `HETFS_ENVIRONMENT`. It recognizes Linux, macOS, MSYS, Cygwin, FreeBSD, OpenBSD, NetBSD, and WSL, and adds existing Homebrew `bin` and `sbin` directories to `PATH`.

Zsh preserves an explicit `ZDOTDIR` and adds `~/.local/bin` when it exists. Add platform detection only when a Zsh feature needs it. Homebrew discovery needs a separate decision after validating macOS login-shell `PATH` behavior.

### 4.3 Editor integration

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Module | `editor.bash` | `editor.zsh` | Implemented |
| `HETFS_EDITOR_OVERRIDE` sets both variables | Yes | Yes | Implemented |
| Preserve `VISUAL` and `EDITOR` | Yes | Yes | Implemented |
| Executable discovery | `type -P` | `whence -p` | Implemented |
| Neovim preference and Vim alias | Yes | Yes | Implemented |
| Precedence tests | Incomplete | Incomplete | Pending |

Precedence in both shells:

1. A valid `HETFS_EDITOR_OVERRIDE`.
2. Existing `VISUAL`.
3. Existing `EDITOR`.
4. The first available candidate editor.

Without a valid override, existing values are preserved and missing ones filled. Tests must cover valid and invalid overrides, existing values, missing executables, and the Vim alias.

### 4.4 Shell options

| Behavior | Bash | Zsh | Status |
|---|---|---|---|
| Change directory by name | `autocd` | `AUTO_CD` not set | Blocked |
| Disable terminal bell | Not configured | `NO_BEEP` not set | Blocked |
| Numeric glob sorting | Not configured | `NUMERIC_GLOB_SORT` not set | Blocked |
| Directory spelling correction | `cdspell`, `dirspell` | Not configured | Gap |
| Recursive globbing | `globstar` | Native | Intentional |
| Window size tracking | `checkwinsize` | Native | Intentional |

**Known source mismatch:** `.zshrc` loads `options.zsh`, but that file configures history and sets none of `AUTO_CD`, `NO_BEEP`, or `NUMERIC_GLOB_SORT`. The startup test and README expect all three.

### 4.5 History

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Active module | `history.bash` | `options.zsh` | Partial |
| In-memory size | `HISTSIZE=100000` | `HISTSIZE=100000` | Untested |
| File size | `HISTFILESIZE=200000` | `SAVEHIST=100000` | Untested |
| Append | `histappend` | `APPEND_HISTORY` | Implemented |
| Duplicate filtering | `ignoreboth:erasedups` | Multiple options | Partial |
| Ignore leading-space commands | `ignoreboth` | `HIST_IGNORE_SPACE` | Implemented |
| Share concurrent sessions | Not configured | `SHARE_HISTORY` | Gap |
| XDG history location | Not configured | Supported | Gap |
| Preserve explicit values | Yes | Yes | Implemented |
| Per-feature controls | None | `HETFS_ZSH_*` | Gap |

Bash preserves existing `HISTCONTROL`, `HISTSIZE`, `HISTFILESIZE`, and `HISTTIMEFORMAT`. Because `erasedups` cleans the in-memory list, `histappend` can still leave duplicates in the file.

Zsh preserves configured limits and `HISTFILE`, prefers an existing writable XDG state directory, and otherwise uses `~/.zsh_history`.

**Consolidation needed:** `history.zsh` holds an older implementation that `.zshrc` does not load. Keep one source of truth, with options and history clearly separated.

### 4.6 Completion

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Initialization | Completion discovery | `compinit` | Intentional |
| Framework detection | `BASH_COMPLETION_VERSINFO` | `_comps`, `compdef` | Implemented |
| Repeat guard | Marker | Marker | Implemented |
| Homebrew completions | Yes | Not explicit | Gap |
| Cache | Framework default | XDG cache | Intentional |
| Menu selection | Native | `zstyle` | Intentional |
| Case-insensitive matching | Not configured | `matcher-list` | Gap |
| Runtime tests | Limited | Limited | Pending |

Bash searches Homebrew and system locations without installing packages. Zsh disables the dump file when no writable XDG cache directory exists. Test repeated sourcing, existing frameworks, missing files, and cache handling.

### 4.7 Aliases and functions

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| General aliases | `aliases.bash` | `aliases.zsh` | Implemented |
| General functions | `functions.bash` (empty) | No general module | Partial |
| Eza, Git, Docker, SSH | `*-aliases.bash` | `*-aliases.zsh` | Implemented |
| Ownership handling | `ownership.bash` | Per-module helpers | Implemented |
| Conflict tests | Limited | None | Pending |

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` (default) | Preserve existing aliases and functions. |
| `hetfs` | Replace conflicting aliases and functions. |

Invalid values warn and fall back to `user`. The policy covers aliases and functions, not installed commands.

### 4.8 External tools

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| fzf, Zoxide, Starship, Eza | Modules | Modules | Implemented |
| Executable checks | Yes | Yes | Implemented |
| Disable controls | `HETFS_BASH_DISABLE_*` | `HETFS_ZSH_DISABLE_*` | Implemented |
| Failure isolation | Partial | Partial | Untested |
| Command ownership | Precedence helper | Module helpers | Partial |
| Runtime tests | Limited | None | Pending |

Disable suffixes are `FZF`, `ZOXIDE`, `STARSHIP`, and `EZA`.

Each integration MUST document its executable and minimum version, initialization command, disable control, behavior when missing or failing, effect on user settings, and idempotency.

Zoxide defines `z` and `zi`. Apply ownership consistently, and do not remove existing definitions before the generated code is validated.

### 4.9 Prompt

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Native fallback | `prompt.bash` | `prompt.zsh` | Implemented |
| Starship | `starship.bash` | `starship.zsh` | Implemented |
| Ownership marker | `HETFS_BASH_PROMPT_ENGINE` | `HETFS_ZSH_PROMPT_ENGINE` | Implemented |
| Disable fallback | `HETFS_BASH_DISABLE_PROMPT` | `HETFS_ZSH_DISABLE_PROMPT` | Implemented |
| Preserve external prompt | `HETFS_BASH_PRESERVE_PROMPT` | `HETFS_ZSH_PRESERVE_PROMPT` | Implemented |
| Failure tests | None | None | Pending |

The fallback MUST NOT overwrite a preserved prompt or an active Starship prompt.

### 4.10 Plugins

Plugins are intentionally Zsh-only. Add a Bash loader only if a concrete need justifies its cost.

`plugins.zsh` uses `${ZDOTDIR:-$HOME/.config/zsh}/plugins`, loads plugins optionally, tracks them in `_HETFS_ZSH_LOADED_PLUGINS`, and never clones during startup. `zplugin-update` runs `git pull --ff-only` on demand, and an existing command of that name is preserved.

**Current source order (provisional):**

1. `zsh-vi-mode`
2. `zsh-autosuggestions`
3. `zsh-history-substring-search`
4. `fast-syntax-highlighting`

The README documents a different order. Align it with the source once testing settles the order.

Tests MUST cover history search, highlighting afterward, autosuggestions, vi-mode keymaps and later key bindings, ZLE widgets and recursion, re-sourcing, and missing or failing plugins.

## 5. Test Coverage

| Test file | Coverage |
|---|---|
| `tests/bash/test-startup.sh` | Precedence (including invalid values), aliases, non-interactive isolation, disable switch, interactive startup, alias expansion restoration |
| `tests/bash/test-ssh-wrapper.sh` | SSH wrapper behavior |
| `tests/zsh/test-startup.sh` | Syntax, XDG defaults, `PATH`, non-interactive isolation, loader preservation, repeated sourcing, module failures, interactive startup |

The Zsh suite expects shell options that the source does not set, so it cannot yet serve as a release gate.

A test script's presence does not mean it passed. Record the shell version, platform, command, exit status, summary, and skips. Zsh exit status `77` means skipped, not passed. No CI workflow has been established.

## 6. Outstanding Work

### Bash

- Extend tests to editor selection, XDG, platform, `PATH`, history, completion, prompt, integrations, failures, ownership, and repeated sourcing.
- Validate local override behavior.
- Validate Linux, macOS, WSL, and MSYS.

### Zsh

- Resolve the `options.zsh` and `history.zsh` mismatch.
- Restore the documented options, or remove them from tests and docs.
- Extend tests to editor selection, history, completion, ownership, prompt, integrations, and plugins.
- Test login, non-login, interactive, and non-interactive startup.
- Align plugin documentation with source.
- Validate Linux and macOS, including login-shell `PATH` order. Assess Windows-compatible environments separately.

### Cross-shell

- Compare editor precedence, disable controls, ownership, and equivalent aliases.
- Record a decision for every Gap and document intentional differences.
- Establish independent regression suites in CI.

## 7. Release Criteria

1. Both shells meet their startup contracts with passing regression suites.
2. Optional integrations fail independently.
3. Editor, history, completion, prompt, and ownership behavior are tested.
4. Zsh plugin order passes runtime tests.
5. Platform claims are backed by validation.
6. Every Gap is closed or recorded as intentional.
7. No Blocked items or critical defects remain.

## 8. Maintenance

Update this document when features, behavior, tests, platform claims, or release criteria change.

## 9. Related Documents

- [Bash Documentation](../bash/README.md)
- [Zsh Documentation](../zsh/README.md)
- [Configuration Contract](./architecture/configuration-contract.md)
- [Repository Boundaries](./architecture/repository-boundaries.md)
- [Shell Support](./architecture/shell-support.md)
