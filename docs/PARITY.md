# Bash and Zsh Feature Parity

**Project:** HETFS Shell Config · **Status:** In progress · **Scope:** Bash, Zsh

## 1. Purpose

This document tracks implementation coverage and behavioral consistency between the Bash and Zsh configurations, including intentional differences, gaps, and testing needed before release.

Parity means consistent, documented behavior where equivalence is intended. It does not mean identical source code or option names.

## 2. Principles

- Each shell MUST use its own native syntax and startup mechanisms, without depending on the other.
- Equivalent functionality SHOULD behave predictably in both.
- Differences MUST be documented. A native difference is not automatically a defect.
- Each shell MUST have its own syntax and runtime tests.
- Optional integrations MUST detect their executable, honor documented disable controls, preserve user configuration, fail without breaking startup, and never install or download anything.
- Features SHOULD NOT be added only to make the matrix symmetrical.

## 3. Status Labels

| Status | Meaning |
|---|---|
| Implemented | Source exists in both shells. This does not imply tested or production-ready. |
| Partial | Behavior or coverage is incomplete. |
| Gap | Present in one shell only, with no decision recorded. |
| Intentional | The shells differ by design. |
| Untested | Source exists, but tests have not established its behavior. |
| Pending | Required work has not been completed. |

## 4. Parity Matrix

### 4.1 Startup and initialization

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Interactive entry point | `.bashrc` | `.zshrc` | Intentional |
| Non-interactive environment | `.bashrc` returns early | `.zshenv` | Intentional |
| Disable configuration | `HETFS_BASH_DISABLE` | `HETFS_ZSH_DISABLE` | Implemented |
| Required and optional module loaders | Dedicated | Dedicated | Implemented |
| Module failure reporting | Yes | Yes | Implemented |
| Repeat-sourcing protection | Per module | Per module | Partial |
| Local override | `bash/local.bash` (XDG config) | None documented | Gap |
| Startup regression suite | None | Existing test | Pending (Bash), Partial (Zsh) |

### 4.2 Environment and platform

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| XDG config, data, cache, state defaults | `environment.bash` | `.zshenv` | Implemented |
| Preserve existing XDG values | Yes | Yes | Implemented |
| OS, WSL, MSYS, Cygwin detection | `platform.bash` | None | Gap |
| User binary directory in `PATH` | `path.bash` | `.zshenv` | Implemented |
| Duplicate `PATH` prevention | `path.bash` | `.zshenv` | Implemented |
| Homebrew path discovery | `path.bash` | None | Gap |

Bash exposes `HETFS_OS` and `HETFS_ENVIRONMENT`. Zsh sets XDG defaults, respects an explicit `ZDOTDIR`, and adds `~/.local/bin` when it exists. Add Zsh platform detection only when something consumes it.

### 4.3 Editor integration

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Editor selection | `editor.bash` | `editor.zsh` | Implemented |
| `HETFS_EDITOR_OVERRIDE` | Yes | Yes | Implemented |
| `VISUAL` and `EDITOR` fallback | Yes | Yes | Implemented |
| Executable checks and Neovim preference | Yes | Yes | Implemented |
| User setting preservation | Intended | Intended | Untested |

Both shells SHOULD follow the same documented precedence.

### 4.4 Shell options

| Behavior | Bash | Zsh | Status |
|---|---|---|---|
| Change directory by name | `autocd` | `AUTO_CD` | Implemented |
| Append history | `histappend` | `APPEND_HISTORY` | Implemented |
| Disable bell | Not configured | `NO_BEEP` | Gap |
| Numeric glob sorting | Not configured | `NUMERIC_GLOB_SORT` | Gap |
| Directory spelling correction | `cdspell`, `dirspell` | Not configured | Gap |
| Recursive globbing | `globstar` | Native | Intentional |
| Window size tracking | `checkwinsize` | Native | Intentional |

### 4.5 History

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Module | `history.bash` | `history.zsh` | Implemented |
| In-memory size | `HISTSIZE=100000` | `HISTSIZE=100000` | Implemented |
| File size | `HISTFILESIZE=200000` | `SAVEHIST=100000` | Intentional |
| Duplicate filtering | `ignoreboth:erasedups` | Native options | Partial |
| Ignore leading-space commands | `ignoreboth` | `HIST_IGNORE_SPACE` | Implemented |
| Sharing across sessions | Not configured | `SHARE_HISTORY` | Gap |
| XDG history location | Not configured | State directory, else `~/.zsh_history` | Gap |
| Existing history preservation | Native | Fallback path | Untested |
| Runtime tests | None | Partial startup coverage | Pending |

In Bash, `erasedups` cleans the in-memory list, so with `histappend` the history file can still collect duplicates. Decide on sharing and file location before standardizing either.

### 4.6 Completion

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Initialization | Completion discovery | `compinit` | Intentional |
| Existing framework detection | Version check | `compdef` check | Implemented |
| Idempotent initialization | Marker | Marker | Implemented |
| Homebrew completions | Yes | Not explicit | Gap |
| Menu selection | Native defaults | `zstyle` | Intentional |
| Case-insensitive matching | Not configured | `matcher-list` | Gap |
| Runtime tests | None | None established | Pending |

Tests SHOULD cover initialization, repeated sourcing, existing frameworks, and missing completion files.

### 4.7 Aliases and functions

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| General aliases | `aliases.bash` | `aliases.zsh` | Implemented |
| General functions | `functions.bash` (empty extension point) | Shell-specific helpers | Partial |
| Eza, Git, Docker, SSH | `*-aliases.bash` | `*-aliases.zsh` | Implemented |
| Alias conflict tests | None | None established | Pending |

### 4.8 External tools

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| fzf | `fzf.bash` | `fzf.zsh` | Implemented |
| Zoxide | `zoxide.bash` | `zoxide.zsh` | Implemented |
| Starship | `starship.bash` | `starship.zsh` | Implemented |
| Missing executable handling | Optional loading | Optional loading and checks | Untested |
| Disable controls | Where implemented | Where implemented | Partial |
| Runtime tests | None | None established | Pending |

Each integration MUST document its required executable, initialization method, disable control, behavior when unavailable, and effect on user configuration.

### 4.9 Prompt

| Feature | Bash | Zsh | Status |
|---|---|---|---|
| Native fallback | `prompt.bash` | `prompt.zsh` | Implemented |
| Starship with ownership marker | Yes | Yes | Implemented |
| Disable native prompt | `HETFS_BASH_DISABLE_PROMPT` | `HETFS_ZSH_DISABLE_PROMPT` | Implemented |
| Preserve external prompt | `HETFS_BASH_PRESERVE_PROMPT` | `HETFS_ZSH_PRESERVE_PROMPT` | Implemented |
| Initialization tests | None | None established | Pending |

The fallback MUST NOT overwrite a user-owned prompt.

### 4.10 Plugins

Plugin loading is intentionally Zsh-only. Add a Bash loader only if a concrete need justifies its maintenance and startup cost.

`plugins.zsh` provides a plugin directory (`ZPLUGINDIR`), load tracking, optional loading, and manual updates (`zplugin-update`). Supported plugins:

- `zsh-autosuggestions`
- `zsh-history-substring-search`
- `zsh-vi-mode`
- `fast-syntax-highlighting`

**Load order is provisional.** History substring search currently loads before syntax highlighting. Test:

- Up and Down history search.
- Highlighting after selecting a history result.
- Autosuggestions.
- Vi-mode keymaps, including other key bindings after `zsh-vi-mode` initializes.
- ZLE widget registration and recursive widget errors.
- Re-sourcing.

## 5. Outstanding Work

### Bash

- Establish a regression suite.
- Review editor integration and local override behavior.
- Test interactive and non-interactive behavior, module loading, repeated sourcing, and missing tools.
- Validate history, completion, prompt ownership, and Starship fallback.
- Validate Linux, macOS, WSL, and MSYS.

### Zsh

- Strengthen the startup regression suite.
- Review editor integration.
- Test `.zshenv`, interactive startup, module loading, repeated sourcing, and missing tools.
- Validate history, completion, prompt ownership, and Starship fallback.
- Test plugin order and ZLE behavior.
- Validate Linux and macOS, including `PATH` order in macOS login shells. Assess Windows-compatible environments separately.

### Cross-shell

- Compare editor precedence, disable controls, and equivalent aliases.
- Record a decision for every Gap.

## 6. Release Criteria

Parity is acceptable for release when:

1. Both shells meet their startup contracts and have independent regression suites.
2. Required modules load predictably and optional integrations fail independently.
3. Editor precedence, history, completion, and prompt ownership are documented and tested.
4. Equivalent aliases behave consistently.
5. Zsh plugin order passes runtime tests.
6. Platform claims are backed by validation.
7. Every Gap is closed or recorded as intentional.
8. No critical startup or configuration defects remain.

## 7. Maintenance

Update this document when features, behavior, integrations, test results, platform claims, or release criteria change. Status MUST reflect actual source and test coverage.

## 8. Related Documents

- [Bash Documentation](../bash/README.md)
- [Zsh Documentation](../zsh/README.md)
- [Configuration Contract](./architecture/configuration-contract.md)
- [Repository Boundaries](./architecture/repository-boundaries.md)
- [Shell Support](./architecture/shell-support.md)

---

**HETFS LTD.** Code for a Brighter Future.
