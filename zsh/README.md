# HETFS Shell Config: Zsh

A modular, predictable interactive Zsh environment with native configuration and optional integrations.

## Overview

- Native Zsh startup behavior
- Environment bootstrap kept separate from interactive initialization
- Focused modules with clear responsibilities
- Optional integrations that fail gracefully
- Existing user commands and settings preserved
- No installation, directory creation, or network access during startup

## Requirements

| Requirement | Details |
| --- | --- |
| Zsh | Required |
| Home directory | Required for default configuration paths |
| Bash | Required to run `setup-zsh.sh` |
| Git | Required to install or update plugins |

External applications and plugins are optional. They are skipped when unavailable or disabled.

## Directory Structure

```text
shell-config/
├── zsh/
│   ├── .zshenv
│   ├── .zshrc
│   └── *.zsh
├── setup-zsh.sh
└── README.md
```

| File | Responsibility |
| --- | --- |
| `.zshenv` | Environment bootstrap and XDG defaults |
| `.zshrc` | Interactive configuration and module loading |
| `editor.zsh` | Editor resolution |
| `options.zsh` | Shell options |
| `history.zsh` | Command history |
| `completion.zsh` | Native completion |
| `aliases.zsh` | General aliases and listing fallbacks |
| `eza-aliases.zsh` | eza aliases and helpers |
| `git-aliases.zsh` | Git aliases |
| `docker-aliases.zsh` | Docker and Compose aliases |
| `ssh-aliases.zsh` | SSH defaults, helpers, and completion |
| `starship.zsh` | Starship prompt |
| `zoxide.zsh` | Directory navigation |
| `fzf.zsh` | Fuzzy finding |
| `plugins.zsh` | Plugin loading and updates |
| `prompt.zsh` | Native fallback prompt |

## Installation

### 1. Provision the State Directory

From the repository root:

```bash
bash setup-zsh.sh
```

The script:

1. Validates `HOME` and resolves the XDG state directory.
2. Creates the `zsh` state directory with `700` permissions.
3. Copies `~/.zsh_history` there if no destination history exists, with `600` permissions.

The destination is `${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history`. Migration is a copy, not a merge: existing history is never overwritten, and the original file is left untouched. The script is safe to run again.

### 2. Deploy the Configuration

Back up existing startup files, then copy or link:

| Repository file | Destination |
| --- | --- |
| `zsh/.zshenv` | `~/.zshenv` |
| `zsh/.zshrc` | `~/.config/zsh/.zshrc` |
| `zsh/*.zsh` | `~/.config/zsh/` |

If you set `XDG_CONFIG_HOME` or `ZDOTDIR`, adjust the destinations to match.

## Startup Behavior

### Environment Bootstrap

`.zshenv` runs for every Zsh invocation, including scripts, so keep it minimal. It:

- Sets XDG defaults when `HOME` is available
- Sets `ZDOTDIR` to `$XDG_CONFIG_HOME/zsh` if unset
- Adds `~/.local/bin` to `PATH` once, if the directory exists
- Preserves explicitly configured values

### Interactive Initialization

`.zshrc` loads in this order:

1. Check that the shell is interactive.
2. Check `HETFS_ZSH_DISABLE`.
3. Load core modules: editor, options, history, completion.
4. Load aliases: eza, general, Git, Docker, SSH.
5. Initialize integrations: Starship, zoxide, fzf.
6. Load plugins.
7. Initialize the fallback prompt.
8. Remove temporary loader functions.

If a core module is missing, unreadable, or fails, initialization stops. A missing optional module is skipped, and an optional failure does not block startup.

## Core Features

### Editor

`editor.zsh` exports `EDITOR` and `VISUAL`, choosing in this order:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available of `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, `notepad`

A valid override sets both variables. Otherwise, existing values are preserved and missing ones filled. When Neovim is selected and `vim` is undefined, a `vim` alias is added.

```zsh
export HETFS_EDITOR_OVERRIDE=nvim   # command name or executable path
```

### Shell Options

| Option | Effect |
| --- | --- |
| `AUTO_CD` | Change directories by entering a path |
| `NO_BEEP` | Disable the terminal bell |
| `NUMERIC_GLOB_SORT` | Sort filenames numerically |

### History

- Up to 100,000 entries in memory and on disk
- Appended and shared across sessions
- Duplicates and commands starting with a space filtered

The XDG history file is used only if its directory exists and is writable. Otherwise, Zsh uses `~/.zsh_history`.

### Completion

Native completion offers menu selection and case-insensitive matching. It respects previously initialized completion, avoids repeat initialization, and registers SSH hosts. It caches in the XDG cache directory only if that already exists and is writable.

## Aliases

Alias modules provide shortcuts only and preserve user-defined commands, functions, and aliases.

### Directory Listing

| Alias | With eza | Fallback |
| --- | --- | --- |
| `ls` | Listing with icons | Platform-aware color |
| `ll` | Detailed with Git status | Detailed |
| `la` | Detailed, including hidden | Include hidden |
| `l` | One entry per line | Compact |

`..` and `...` move up one and two directories.

| eza helper | Purpose |
| --- | --- |
| `eza-ls` | General listing |
| `lt` | Depth-limited tree |
| `treeg` | Git-aware tree |
| `llt` | Sort by modification time |
| `lls` | Sort by size |
| `lsd` | Directories only |
| `eza-info` | Version and configuration details |
| `eza-test` | Diagnostic listing |

### Git and Docker

- **Git:** Shortcuts only, with no changes to Git configuration.
- **Docker:** Containers, images, networks, volumes, Compose, contexts, and system operations.

### SSH

Requires the OpenSSH client. Provides configurable defaults, connection shortcuts and checks, public-key distribution, remote commands, tunneling, SCP helpers, host discovery, configuration inspection, key management, and completion.

`ssh-copy-id`, `ssh-agent`, `ssh-add`, and `scp` are optional. Startup never starts an agent, generates keys, edits SSH configuration, or opens connections.

## Integrations

### Zoxide

If `z` or `zi` already exists, native zoxide initialization is skipped.

| Command | Purpose |
| --- | --- |
| `za` | Add a directory |
| `zq` | Query matches |
| `zl` | List matches |
| `zr` | Remove a directory |
| `zc` | Clear the database (requires a terminal and confirmation) |

### fzf

Uses `fzf --zsh` to generate the integration and avoids repeat initialization.

### Prompt

Starship initializes first and becomes active only if enabled, installed, and successful. Otherwise, `prompt.zsh` provides the native prompt, which never modifies `RPROMPT`.

## Plugins

Plugins load in this order:

1. [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
2. [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
3. [zsh-vi-mode](https://github.com/jeffreytse/zsh-vi-mode)
4. [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)

### Installation

Install manually, keeping directory names identical to repository names:

```zsh
plugin_dir="${ZDOTDIR:-$HOME/.config/zsh}/plugins"
mkdir -p "$plugin_dir"

git clone https://github.com/zsh-users/zsh-autosuggestions \
  "$plugin_dir/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-history-substring-search \
  "$plugin_dir/zsh-history-substring-search"
git clone https://github.com/jeffreytse/zsh-vi-mode \
  "$plugin_dir/zsh-vi-mode"
git clone https://github.com/zdharma-continuum/fast-syntax-highlighting \
  "$plugin_dir/fast-syntax-highlighting"
```

Restart Zsh to load them.

### Updating

```zsh
zplugin-update
```

This runs `git pull --ff-only` in each installed plugin. Updates never run automatically. Missing plugins are skipped, and load failures are reported without blocking the others.

## Configuration Controls

| Variable | Behavior when set |
| --- | --- |
| `HETFS_ZSH_DISABLE` | Skip interactive configuration (`.zshenv` still runs) |
| `HETFS_EDITOR_OVERRIDE` | Use the specified editor |
| `HETFS_ZSH_DISABLE_PROMPT` | Disable the native prompt |
| `HETFS_ZSH_PRESERVE_PROMPT` | Keep an external prompt |
| `HETFS_ZSH_DISABLE_STARSHIP` | Disable Starship |
| `HETFS_ZSH_DISABLE_ZOXIDE` | Disable zoxide |
| `HETFS_ZSH_DISABLE_EZA` | Disable eza |
| `HETFS_ZSH_DISABLE_FZF` | Disable fzf |

## Ownership and Scope

HETFS owns `zsh/`, `setup-zsh.sh`, and the shell-side integrations. It does not own application or terminal configuration, package management, plugin maintenance, or system-wide shell settings.

## Development and Validation

```bash
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc
find zsh -type f -name '*.zsh' -print0 | xargs -0 -r -n 1 zsh -n
bash -n setup-zsh.sh
```

Changes must preserve native startup behavior, module boundaries, repeat-sourcing safety, user settings, prompt coordination, plugin order, and safe history migration. Run the Zsh startup regression suite when enabled.

## Design Principle

> Keep startup predictable. Keep modules focused. Preserve native behavior. Keep external dependencies independent.
