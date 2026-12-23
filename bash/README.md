# HETFS Shell Config: Bash

A modular Bash configuration for consistent, predictable interactive shells. It targets **Bash 4.4+** on Linux, macOS, Windows Subsystem for Linux (WSL), and MSYS.

## Overview

Shell initialization is split into focused modules, each with a single responsibility. This makes the configuration easier to maintain, extend, test, and troubleshoot.

`.bashrc` is the single entry point. The implementation follows these principles:

- Modular design with clear ownership boundaries
- Interactive-only initialization
- No installation, package management, or network access during startup
- No destructive startup operations
- Optional integrations that fail gracefully
- Support for user-owned local overrides
- Compatibility with native Bash startup behavior

## Requirements

| Requirement | Details |
| --- | --- |
| Bash | 4.4 or newer |
| Operating system | Linux, macOS, WSL, or MSYS |
| Home directory | Required for the default local configuration path |

External applications are optional. HETFS does not install or update them.

## Directory Structure

```text
bash/
├── .bashrc
└── modules/
    ├── environment.bash
    ├── editor.bash
    ├── platform.bash
    ├── path.bash
    ├── options.bash
    ├── history.bash
    ├── completion.bash
    ├── aliases.bash
    ├── functions.bash
    ├── eza-aliases.bash
    ├── git-aliases.bash
    ├── docker-aliases.bash
    ├── ssh-aliases.bash
    ├── fzf.bash
    ├── zoxide.bash
    ├── starship.bash
    └── prompt.bash
```

All modules live in the flat `modules/` directory.

## Modules

### Core (required)

| Module | Responsibility |
| --- | --- |
| `environment.bash` | Standard environment variables and XDG defaults |
| `editor.bash` | Editor resolution and export |
| `platform.bash` | Platform detection and platform-specific behavior |
| `path.bash` | Executable search path |
| `options.bash` | Shell options |
| `history.bash` | Command history |
| `completion.bash` | Native completion |

### General Utilities

| Module | Responsibility |
| --- | --- |
| `aliases.bash` | General-purpose aliases |
| `functions.bash` | Reusable shell functions |

### Application Aliases

| Module | Responsibility |
| --- | --- |
| `eza-aliases.bash` | eza directory-listing aliases and helpers |
| `git-aliases.bash` | Git aliases |
| `docker-aliases.bash` | Docker and Docker Compose aliases |
| `ssh-aliases.bash` | SSH aliases |

These modules provide shell shortcuts only. They do not manage application configuration, and they should not overwrite existing user-defined commands, aliases, or functions.

If eza is unavailable or its integration is disabled, `aliases.bash` provides portable directory-listing fallbacks.

### Optional Integrations

| Module | Integration |
| --- | --- |
| `fzf.bash` | fzf |
| `zoxide.bash` | zoxide directory navigation |
| `starship.bash` | Starship prompt |

### Prompt

`prompt.bash` provides the native Bash prompt. It loads after Starship and must preserve an active Starship prompt. When Starship is unavailable, the native prompt is used.

## Initialization

### Loading Order

1. Check that the shell is interactive.
2. Check `BASHRC_DISABLE`.
3. Validate the Bash version.
4. Resolve the module directory.
5. Load core modules: environment, editor, platform, path, options, history, completion.
6. Load general utilities: aliases, functions.
7. Load application aliases: eza, Git, Docker, SSH.
8. Load integrations: fzf, zoxide, Starship.
9. Load the native prompt.
10. Load user overrides.
11. Clean up.

The order matters because some modules depend on earlier ones.

### Required and Optional Modules

| Behavior | Required | Optional |
| --- | --- | --- |
| Missing module | Initialization stops | Module is skipped |
| Load failure | Initialization stops and the module is reported | Failure is reported and loading continues |

### Non-Interactive Shells

Non-interactive shells return before loading any modules, so scripts and automation are unaffected.

```bash
case $- in
  *i*) ;;
  *) return 0 ;;
esac
```

### Disabling the Configuration

Set `BASHRC_DISABLE` before sourcing the HETFS `.bashrc`:

```bash
export BASHRC_DISABLE=1
```

To resume normal initialization:

```bash
unset BASHRC_DISABLE
```

## Editor Configuration

`editor.bash` exports `EDITOR` and `VISUAL`, choosing in this order:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available fallback: `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, `notepad`

A valid override sets both variables. Without one, existing preferences are preserved.

When Neovim is selected and no `vim` command, function, or alias exists, a `vim` compatibility alias is created.

Set the override before loading HETFS, using a command name or a path:

```bash
export HETFS_EDITOR_OVERRIDE=nvim
export HETFS_EDITOR_OVERRIDE=/usr/local/bin/nvim   # alternative
```

The module does not install editors or modify their configuration.

## Local Configuration

Personal settings belong in `$XDG_CONFIG_HOME/bash/local.bash`, or `~/.config/bash/local.bash` if `XDG_CONFIG_HOME` is unset.

It loads after all HETFS modules, so you can add aliases and functions, override variables, or customize the prompt. A load failure produces a warning without blocking the session.

```bash
# ~/.config/bash/local.bash
alias ll='ls -lah'
alias gs='git status --short'

export EDITOR=nvim
export VISUAL=nvim

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}
```

## Adding a Module

Add a module when new functionality has a distinct responsibility. Every module should:

- Have one clear responsibility and a descriptive `.bash` filename
- Avoid installation, updates, network access, and destructive operations
- Check for external commands before using them
- Fail gracefully when optional dependencies are missing
- Avoid unnecessary global variables
- Be safe to source repeatedly
- Include ShellCheck directives where needed

```bash
# HETFS Shell Config
# Example integration module.
# SPDX-License-Identifier: MIT

[[ -n ${HETFS_BASH_DISABLE_EXAMPLE-} ]] && return 0

if ! command -v example >/dev/null 2>&1; then
  return 0
fi

# Add integration behavior here.
```

Use the optional loader for integrations. Reserve the required loader for core functionality.

## Configuration Ownership

| Path | Owner |
| --- | --- |
| `bash/.bashrc` | HETFS |
| `bash/modules/*.bash` | HETFS |
| `~/.config/bash/local.bash` (or XDG equivalent) | User |

HETFS does not modify files outside its ownership. Customize through `local.bash`, not by editing managed modules.

## Development and Validation

Validate modules before adding them to the loader:

```bash
# Check the Bash version
bash --version

# Check syntax
bash -n bash/.bashrc
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r -n 1 bash -n

# Lint
shellcheck --shell=bash bash/.bashrc bash/modules/*.bash
```

Changes must preserve:

- Interactive-only initialization and Bash 4.4+ compatibility
- Required and optional module behavior
- Repeat-sourcing safety
- Native completion and startup behavior
- Editor preference preservation
- Starship and native prompt coordination
- User-owned local overrides

Run the Bash startup test suite when the project has it enabled.

## Design Principle

> Keep the entry point predictable. Keep modules focused. Keep user configuration independent.
