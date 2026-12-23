# HETFS Shell Config: Bash

A modular configuration for consistent, predictable interactive Bash shells. It targets Bash 4.4+ on Linux, macOS, Windows Subsystem for Linux (WSL), and MSYS.

## Overview

`.bashrc` is the single entry point, with initialization split into focused modules:

- Interactive-only initialization.
- No installation, network access, or destructive operations during startup.
- Optional integrations that fail gracefully.
- Configurable precedence for aliases and functions.
- User-owned local overrides.
- Compatibility with native Bash startup behavior.

## Requirements

| Requirement | Details |
|---|---|
| Bash | 4.4 or newer |
| Operating system | Linux, macOS, WSL, or MSYS |
| Home directory | Required for the default local configuration path |

External applications are optional.

## Installation

Back up your existing startup files, then make the repository's `.bashrc` your Bash configuration entry point. On macOS, set up a supported Bash version first.

### macOS

The system Bash (3.2) is too old. The setup script installs or upgrades Bash through Homebrew and makes it your login shell.

You need [Homebrew](https://brew.sh) and a regular user account with `sudo` access. From the repository root, run the script **without** `sudo`:

```bash
bash scripts/macos/setup-bash.sh
```

The script:

1. Checks the operating system and user, then locates Homebrew.
2. Updates Homebrew and installs or upgrades Bash.
3. Confirms that the version is 4.4 or newer.
4. Adds the new Bash to `/etc/shells` if needed.
5. Adds a managed block to your login profile.
6. Changes your login shell if needed.

#### Login profile

The script uses the first of these that exists, or creates `~/.bash_profile`:

1. `~/.bash_profile`
2. `~/.bash_login`
3. `~/.profile`

The managed block sits between these markers:

```bash
# >>> HETFS macOS Bash >>>
# <<< HETFS macOS Bash <<<
```

It initializes Homebrew and sources `~/.bashrc`, unless an existing source line is detected. An existing profile is backed up with a timestamp first. If the block is already present, the profile is left unchanged.

#### Verify

Open a new terminal window and run:

```bash
echo "$SHELL"
echo "$BASH_VERSION"
```

`$SHELL` is typically `/opt/homebrew/bin/bash` on Apple Silicon or `/usr/local/bin/bash` on Intel.

#### Revert

To return to the macOS default shell:

```bash
chsh -s /bin/zsh
```

This does not remove Homebrew Bash, its `/etc/shells` entry, or the profile block.

## Directory Structure

```text
.
├── bash/
│   ├── .bashrc
│   └── modules/
│       └── *.bash
└── scripts/
    └── macos/
        └── setup-bash.sh
```

## Modules

| Group | Module | Responsibility |
|---|---|---|
| Core | `environment.bash` | Environment variables and XDG defaults |
| Core | `editor.bash` | Editor resolution |
| Core | `platform.bash` | Platform detection and behavior |
| Core | `path.bash` | Executable search path |
| Core | `options.bash` | Shell options |
| Core | `history.bash` | Command history |
| Core | `completion.bash` | Native completion |
| Utility | `aliases.bash` | General aliases and listing fallbacks |
| Utility | `functions.bash` | Reusable functions |
| Application | `eza-aliases.bash` | eza aliases and helpers |
| Application | `git-aliases.bash` | Git aliases |
| Application | `docker-aliases.bash` | Docker and Compose aliases |
| Application | `ssh-aliases.bash` | SSH aliases |
| Integration | `fzf.bash` | Fuzzy finding |
| Integration | `zoxide.bash` | Directory navigation |
| Integration | `starship.bash` | Starship prompt |
| Prompt | `prompt.bash` | Native fallback prompt |

The native prompt does not replace an active Starship prompt.

## Initialization

### Loading order

Some modules depend on earlier ones, so order matters:

1. Check that the shell is interactive.
2. Check the disable switch.
3. Validate the Bash version.
4. Resolve the module directory.
5. Load configuration precedence settings.
6. Load core modules.
7. Load utilities.
8. Load application aliases.
9. Load integrations.
10. Load the native prompt.
11. Load user overrides.
12. Clean up.

### Failure handling

| Situation | Core modules | Optional modules |
|---|---|---|
| Missing | Initialization stops | Skipped |
| Fails to load | Initialization stops and reports the module | Failure is reported and loading continues |

### Disabling the configuration

Set this before `.bashrc` is sourced:

```bash
export HETFS_BASH_DISABLE=1
```

To resume, unset it and start a new shell:

```bash
unset HETFS_BASH_DISABLE
```

`BASHRC_DISABLE` is deprecated but still supported.

## Alias and Function Precedence

Set `HETFS_CONFIG_PRECEDENCE` before `.bashrc` is sourced:

| Value | Behavior |
|---|---|
| `user` | Default. Preserves existing aliases and functions. |
| `hetfs` | HETFS definitions replace conflicting ones that exist when the modules load. |

```bash
export HETFS_CONFIG_PRECEDENCE=hetfs
```

An invalid value produces a warning and falls back to `user`. External executables do not prevent HETFS from defining aliases. Because `local.bash` loads last, your definitions there override HETFS ones under either setting.

## Editor Configuration

`editor.bash` exports `EDITOR` and `VISUAL`, choosing in this order:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available of `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, `notepad`

A valid override sets both variables. Otherwise, existing preferences are preserved. The override accepts a command name or path:

```bash
export HETFS_EDITOR_OVERRIDE=nvim
```

When Neovim is selected and `vim` is not defined, a `vim` alias is created.

## Local Configuration

Put personal settings in `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`. It loads after all HETFS modules, and a load failure only produces a warning.

```bash
alias gs='git status --short'

export EDITOR=nvim
export VISUAL=nvim

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}
```

## Adding a Module

Each module should:

- Have one responsibility and a descriptive `.bash` filename.
- Check for external commands before using them.
- Fail gracefully when optional dependencies are missing.
- Avoid installation, network access, destructive operations, and unnecessary globals.
- Be safe to source repeatedly.
- Include ShellCheck directives where needed.

```bash
# HETFS Shell Config
# Example integration module.
# SPDX-License-Identifier: MIT

[[ -n ${HETFS_BASH_DISABLE_EXAMPLE-} ]] && return 0
command -v example >/dev/null 2>&1 || return 0

# Add integration behavior here.
```

## Ownership

| Path | Owner |
|---|---|
| `bash/.bashrc` and `bash/modules/*.bash` | HETFS |
| `scripts/macos/setup-bash.sh` | HETFS |
| Managed block in the login profile | HETFS |
| Other login profile content | User |
| `local.bash` | User |

## Development and Validation

Run from the repository root.

```bash
# Syntax
bash -n bash/.bashrc
bash -n scripts/macos/setup-bash.sh
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r -n 1 bash -n

# Static analysis
shellcheck --shell=bash \
  bash/.bashrc \
  bash/modules/*.bash \
  scripts/macos/setup-bash.sh

# Startup tests
bash tests/bash/test-startup.sh
```

Syntax checks do not verify the setup script's behavior. Test it on macOS before release.

## Design Principle

> Keep the entry point predictable. Keep modules focused. Keep user configuration independent.
