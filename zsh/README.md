# HETFS Shell Config: Zsh

A modular, predictable interactive Zsh environment with native configuration and optional integrations.

## Overview

- Native Zsh startup behavior.
- Environment bootstrap kept separate from interactive initialization.
- Focused modules with clear responsibilities.
- Optional integrations that fail gracefully.
- Existing user commands and settings preserved.
- No installation, directory creation, or network access during startup.

## Requirements

| Requirement | Details |
|---|---|
| Zsh | Required |
| Home directory | Required for default configuration paths |
| Bash | Needed to run `setup-zsh.sh` |
| Git | Needed to install or update plugins |

External applications and plugins are optional and skipped when unavailable or disabled.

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
|---|---|
| `.zshenv` | Environment bootstrap and XDG defaults |
| `.zshrc` | Interactive setup and module loading |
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

### 1. Provision the state directory

From the repository root:

```bash
bash setup-zsh.sh
```

The script validates `HOME`, creates `${XDG_STATE_HOME:-$HOME/.local/state}/zsh` with `700` permissions, and copies `~/.zsh_history` to `history` inside it with `600` permissions.

This is a one-time copy, not a merge. Existing destination history is never overwritten, the original is left untouched, and rerunning the script is safe.

### 2. Deploy the configuration

Back up your existing startup files, then copy or link:

| Repository file | Destination |
|---|---|
| `zsh/.zshenv` | `~/.zshenv` |
| `zsh/.zshrc` | `~/.config/zsh/.zshrc` |
| `zsh/*.zsh` | `~/.config/zsh/` |

If you set `XDG_CONFIG_HOME` or `ZDOTDIR`, adjust the destinations.

## Startup Behavior

### Environment bootstrap

`.zshenv` runs for every Zsh invocation, including scripts, so it stays minimal. It:

- Sets XDG defaults when `HOME` is available.
- Sets `ZDOTDIR` to `$XDG_CONFIG_HOME/zsh` if unset.
- Adds `~/.local/bin` to `PATH` once, if the directory exists.
- Preserves explicitly configured values.

It creates no directories and loads no interactive integrations.

### Interactive initialization

`.zshrc` runs these steps in order:

1. Check that the shell is interactive.
2. Check `HETFS_ZSH_DISABLE`.
3. Prevent repeat initialization.
4. Load required modules: editor, options, history, completion.
5. Load optional aliases: eza, general, Git, Docker, SSH.
6. Initialize Starship, zoxide, and fzf.
7. Load plugins.
8. Initialize the fallback prompt.

A required module that is missing, unreadable, or failing stops initialization. Missing optional modules are skipped, and their failures are reported without blocking later modules.

## Core Features

### Editor

`editor.zsh` sets `EDITOR` and `VISUAL` in this priority:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available of `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, `notepad`

A valid override sets both variables. Otherwise, existing values are preserved and missing ones filled. The override accepts a command name or path:

```zsh
export HETFS_EDITOR_OVERRIDE=nvim
```

When Neovim is selected and `vim` is not defined, a `vim` alias is added.

### Shell options

| Option | Effect |
|---|---|
| `AUTO_CD` | Change directory by entering its path |
| `NO_BEEP` | Disable the terminal bell |
| `NUMERIC_GLOB_SORT` | Sort filenames numerically |

### History

Defaults are 100,000 entries in memory (`HISTSIZE`) and on disk (`SAVEHIST`), appended and shared across sessions, with duplicates and space-prefixed commands filtered. Existing non-empty `HISTSIZE`, `SAVEHIST`, and `HISTFILE` values are preserved.

The history file is chosen in this order:

1. A configured `HISTFILE`.
2. `$XDG_STATE_HOME/zsh/history`, if its directory exists and is writable.
3. `$HOME/.zsh_history`.

### Completion

Completion uses `compinit` with menu selection and case-insensitive matching. The dump file goes in the XDG cache directory when it exists and is writable; otherwise, no dump file is used.

## Aliases

Alias modules never override your existing commands, functions, or aliases.

### Directory listing

| Alias | With eza | Fallback |
|---|---|---|
| `ls` | Listing with icons | Platform-aware color |
| `ll` | Detailed, with Git status | Detailed |
| `la` | Detailed, with hidden entries | With hidden entries |
| `l` | One entry per line | Compact |

`..` and `...` move up one and two directories.

With eza, these helpers are also available:

| Helper | Purpose |
|---|---|
| `eza-ls` | General listing |
| `lt` | Depth-limited tree |
| `treeg` | Git-aware tree |
| `llt` | Sort by modification time |
| `lls` | Sort by size |
| `lsd` | Directories only |
| `eza-info` | Version and configuration details |
| `eza-test` | Diagnostic listing |

### Git and Docker

Git shortcuts do not modify Git configuration. Docker shortcuts cover containers, images, networks, volumes, Compose, contexts, and system operations.

### SSH

The SSH module requires the OpenSSH client. It provides configurable defaults, completion for configured hosts, and helpers for connections, key management and distribution, remote commands, tunneling, SCP, host discovery, and configuration inspection.

`ssh-copy-id`, `ssh-agent`, `ssh-add`, and `scp` are optional. Startup never starts an agent, generates keys, edits SSH configuration, or opens connections.

## Integrations

### Zoxide

If `z` or `zi` is already defined, zoxide initialization is skipped.

| Command | Purpose |
|---|---|
| `za` | Add a directory |
| `zq` | Query matches |
| `zl` | List matches |
| `zr` | Remove a directory |
| `zc` | Clear the database (needs a terminal and confirmation) |

### fzf

Integration is generated by `fzf --zsh`, which requires fzf 0.48.0 or newer. It is optional and runs only once.

### Prompt

Starship is used only when installed, enabled, and successfully initialized. Otherwise, `prompt.zsh` provides the native prompt, leaving `RPROMPT` unchanged.

## Plugins

Plugins are optional and currently load in this order:

1. [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
2. [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
3. [zsh-vi-mode](https://github.com/jeffreytse/zsh-vi-mode)
4. [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)

This order is provisional until runtime tests confirm it.

### Install

Keep directory names identical to repository names:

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

### Update

```zsh
zplugin-update
```

This runs `git pull --ff-only` in each installed plugin directory. Updates never run automatically. Missing plugins are skipped, and one plugin's load failure does not block the others.

## Configuration Controls

Set these before `.zshrc` loads, for example in the environment or `.zshenv`.

### General

| Variable | Behavior |
|---|---|
| `HETFS_ZSH_DISABLE` | Skip interactive configuration (`.zshenv` still runs) |
| `HETFS_EDITOR_OVERRIDE` | Select an editor |
| `HETFS_ZSH_DISABLE_PROMPT` | Disable the fallback prompt |
| `HETFS_ZSH_PRESERVE_PROMPT` | Keep an externally configured prompt |
| `HETFS_ZSH_DISABLE_STARSHIP` | Disable Starship |
| `HETFS_ZSH_DISABLE_ZOXIDE` | Disable zoxide |
| `HETFS_ZSH_DISABLE_EZA` | Disable eza integration |
| `HETFS_ZSH_DISABLE_FZF` | Disable fzf integration |

### History

Set a variable to `0` to turn off that default.

| Variable | Effect of `0` |
|---|---|
| `HETFS_ZSH_APPEND_HISTORY` | No appending |
| `HETFS_ZSH_SHARE_HISTORY` | No sharing between sessions |
| `HETFS_ZSH_HIST_IGNORE_DUPS` | Keep consecutive duplicates |
| `HETFS_ZSH_HIST_IGNORE_SPACE` | Record space-prefixed commands |
| `HETFS_ZSH_HIST_EXPIRE_DUPS_FIRST` | No duplicate-first expiration |
| `HETFS_ZSH_HIST_FIND_NO_DUPS` | Show duplicates in searches |
| `HETFS_ZSH_HIST_SAVE_NO_DUPS` | Save duplicates |

## Ownership and Scope

HETFS owns the modules in `zsh/`, `setup-zsh.sh`, and the aliases, functions, and integrations they provide.

It does not own application or terminal configuration, package management, plugin installation and maintenance, or system-wide shell settings.

## Development and Validation

From the repository root:

```bash
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc
find zsh -type f -name '*.zsh' -print0 |
  xargs -0 -r -n 1 zsh -n
bash -n setup-zsh.sh
bash tests/zsh/test-startup.sh
```

Syntax checks do not establish runtime correctness. Also validate:

- Interactive and non-interactive startup, including the disable switch.
- Module loading, failure isolation, and repeat sourcing.
- Preservation of user settings.
- History defaults, overrides, opt-outs, and migration.
- Completion cache handling.
- Prompt ownership and plugin order.

## Design Principle

> Keep startup predictable. Keep modules focused. Preserve native behavior. Keep external dependencies independent.
