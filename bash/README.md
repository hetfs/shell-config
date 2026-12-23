# HETFS Shell Config — Bash

HETFS Shell Config provides a modular Bash configuration for consistent, predictable interactive shell environments.

The Bash implementation targets Bash 4.4 and newer across Linux, macOS, Windows Subsystem for Linux (WSL), and MSYS environments.

## 1. Overview

The Bash configuration separates shell initialization into focused modules.

Each module owns a specific responsibility, making the configuration easier to maintain, extend, test, and troubleshoot.

The implementation follows these principles:

- Modular configuration with clear ownership boundaries
- Interactive-only initialization
- No automatic installation or package management
- No network operations during startup
- No destructive startup operations
- Optional integrations that fail gracefully
- Support for user-owned local overrides
- Compatibility with native Bash startup behavior

The `.bashrc` file is the single entry point for the HETFS Bash configuration.

## 2. Directory Structure

```text
bash/
├── .bashrc
└── modules/
    ├── environment.bash
    ├── platform.bash
    ├── path.bash
    ├── options.bash
    ├── history.bash
    ├── completion.bash
    ├── aliases.bash
    ├── functions.bash
    ├── git-aliases.bash
    ├── docker-aliases.bash
    ├── ssh-aliases.bash
    ├── fzf.bash
    ├── zoxide.bash
    ├── starship.bash
    └── prompt.bash
```

The directory structure separates the Bash entry point from its implementation modules.

All Bash modules reside in the flat `modules/` directory. There is no additional integration subdirectory.

## 3. Requirements

| Requirement | Minimum |
| --- | --- |
| Bash | 4.4 |
| Operating system | Linux, macOS, WSL, or MSYS |
| Home directory | Required for the default local configuration path |

External applications are optional. Their integrations are loaded only when the corresponding module is available.

The configuration does not install or update external applications.

## 4. Module Responsibilities

### Core modules

Core modules provide the foundational shell environment. They are required by the Bash loader.

| Module | Responsibility |
| --- | --- |
| `environment.bash` | Defines shell environment variables |
| `platform.bash` | Provides platform detection and platform-specific behavior |
| `path.bash` | Configures and maintains the executable search path |
| `options.bash` | Configures Bash shell options |
| `history.bash` | Configures command history behavior |
| `completion.bash` | Initializes native Bash completion support |

### General utilities

These modules provide reusable shell functionality.

| Module | Responsibility |
| --- | --- |
| `aliases.bash` | Defines general-purpose command aliases |
| `functions.bash` | Defines reusable shell functions |

### Application aliases

These modules provide application-specific command shortcuts.

| Module | Responsibility |
| --- | --- |
| `git-aliases.bash` | Defines Git command aliases |
| `docker-aliases.bash` | Defines Docker and Docker Compose aliases |
| `ssh-aliases.bash` | Defines SSH-related aliases |

These modules define aliases only. They do not install applications or manage their native configuration.

### Optional integrations

Optional integrations connect Bash with external command-line applications.

| Module | Integration |
| --- | --- |
| `fzf.bash` | Integrates fzf with Bash |
| `zoxide.bash` | Integrates zoxide with Bash directory navigation |
| `starship.bash` | Initializes the Starship prompt when available |

An unavailable optional module is skipped without preventing the remaining configuration from loading.

### Prompt

`prompt.bash` provides the native Bash prompt.

It is loaded after the optional Starship integration. It must preserve an active Starship prompt rather than replacing it.

Keeping prompt configuration separate from Starship initialization allows Bash to retain a native prompt when Starship is unavailable.

## 5. Initialization Flow

The `.bashrc` loader controls module initialization.

The loading sequence is intentional because some modules depend on environment variables or behavior established by earlier modules.

```text
Interactive shell check
        |
        v
BASHRC_DISABLE check
        |
        v
Bash version validation
        |
        v
Resolve module directory
        |
        v
Core modules
        |
        v
General utilities
        |
        v
Optional application aliases
        |
        v
Optional integrations
        |
        v
Native prompt
        |
        v
User local overrides
        |
        v
Cleanup
```

### Loading behavior

The loader distinguishes between required and optional modules.

**Required modules**

- Must exist and be readable
- Stop further initialization if loading fails
- Report the affected module

**Optional modules**

- May be absent
- Are skipped when unavailable
- Report loading failures without stopping the remaining initialization

This approach protects the core shell environment while keeping external integrations optional.

## 6. Interactive Shell Behavior

The configuration is intended for interactive Bash sessions.

Non-interactive shells return before loading modules.

```bash
case $- in
  *i*) ;;
  *) return 0 ;;
esac
```

This prevents interactive configuration from interfering with scripts, automation, and other non-interactive Bash processes.

### Disable HETFS Bash configuration

Set `BASHRC_DISABLE=1` before sourcing the HETFS `.bashrc` to skip its initialization.

```bash
export BASHRC_DISABLE=1
```

The variable can be unset when normal initialization should resume.

```bash
unset BASHRC_DISABLE
```

## 7. Local Configuration

HETFS provides a user-owned extension point:

```text
~/.config/bash/local.bash
```

When `XDG_CONFIG_HOME` is set to an absolute path, the configuration uses:

```text
$XDG_CONFIG_HOME/bash/local.bash
```

The local configuration is loaded after all HETFS modules.

This allows users to:

- Define personal aliases
- Add custom shell functions
- Override environment variables
- Customize prompt behavior
- Add user-specific configuration

Example:

```bash
# ~/.config/bash/local.bash

alias ll='ls -lah'
alias gs='git status --short'

export EDITOR=nvim

function mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}
```

The local configuration is user-owned. HETFS does not manage or overwrite it.

A local configuration loading failure produces a warning but does not prevent the rest of the shell session from starting.

## 8. Adding a Module

New functionality should be introduced through a dedicated module when it has a distinct responsibility.

### Module guidelines

Every module should:

1. Have one clearly defined responsibility
2. Use a descriptive filename ending in `.bash`
3. Avoid installing or updating applications
4. Avoid network operations
5. Avoid destructive startup operations
6. Check external command availability before using it
7. Fail gracefully when optional dependencies are unavailable
8. Avoid unnecessary global variables
9. Be safe to source repeatedly
10. Include appropriate ShellCheck directives when required

### Example module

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

Use the optional module loader for integrations that should not prevent Bash from starting when unavailable.

Use the required module loader only for functionality that the core configuration depends on.

## 9. Configuration Ownership

HETFS Shell Config distinguishes between project-managed configuration and user-owned configuration.

| Configuration | Ownership |
| --- | --- |
| `bash/.bashrc` | HETFS |
| `bash/modules/*.bash` | HETFS |
| `~/.config/bash/local.bash` | User |

The HETFS configuration must not modify files outside its defined ownership.

Local customization belongs in `local.bash` rather than edits to managed modules.

## 10. Development and Validation

Bash modules should be validated before they are integrated into the main loader.

### Recommended validation commands

Check Bash syntax:

```bash
bash -n bash/.bashrc
```

Check individual modules:

```bash
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r -n 1 bash -n
```

Run ShellCheck:

```bash
shellcheck --shell=bash bash/.bashrc bash/modules/*.bash
```

Validate Bash version:

```bash
bash --version
```

### Development requirements

Changes should preserve:

- Interactive-only initialization
- Bash 4.4+ compatibility
- Required and optional module behavior
- Repeat-sourcing safety
- Native completion behavior
- Starship and native prompt coordination
- User-owned local overrides
- Existing native Bash startup behavior

The Bash startup test suite must also be run when its execution is enabled by the project.

## 11. Design Principle

The Bash implementation follows a simple rule:

> Keep the entry point predictable. Keep modules focused. Keep user configuration independent.

This makes the Bash environment easier to maintain without coupling shell initialization to external application installation or system provisioning.
