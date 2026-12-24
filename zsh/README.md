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

| Requirement   | Details                                          |
|---------------|--------------------------------------------------|
| Zsh           | Required                                         |
| Home directory| Required for default configuration paths         |
| Bash          | Needed to run `setup-zsh.sh`                     |
| Git           | Needed to install or update plugins              |

External applications and plugins are optional. Integrations are skipped when their dependencies are unavailable or when explicitly disabled.

## Directory Structure

```
shell-config/
├── zsh/
│   ├── .zshenv
│   ├── .zshrc
│   └── *.zsh
├── setup-zsh.sh
└── README.md
```

| File                | Responsibility                                       |
|---------------------|------------------------------------------------------|
| `.zshenv`           | Environment bootstrap and XDG defaults               |
| `.zshrc`            | Interactive setup and module loading                 |
| `editor.zsh`        | Editor resolution                                    |
| `options.zsh`       | Interactive shell options                            |
| `history.zsh`       | History limits, file selection, and behavior        |
| `completion.zsh`    | Native completion                                    |
| `aliases.zsh`       | General aliases and listing fallbacks                |
| `eza-aliases.zsh`   | eza aliases and helpers                              |
| `git-aliases.zsh`   | Git aliases                                          |
| `docker-aliases.zsh`| Docker and Compose aliases                           |
| `ssh-aliases.zsh`   | SSH defaults, helpers, and completion                |
| `starship.zsh`      | Starship prompt integration                          |
| `zoxide.zsh`        | Directory navigation integration                     |
| `fzf.zsh`           | Fuzzy-finding integration                            |
| `plugins.zsh`       | Plugin loading and updates                           |
| `prompt.zsh`        | Native fallback prompt                               |

## Installation

### 1. Provision the state directory

From the repository root:

```bash
bash setup-zsh.sh
```

The script validates `HOME`, creates `${XDG_STATE_HOME:-$HOME/.local/state}/zsh` with `700` permissions, and copies `~/.zsh_history` to `history` inside it with `600` permissions.

This is a one-time copy, not a merge. Existing destination history is never overwritten, the original file remains untouched, and rerunning the script is safe.

### 2. Deploy the configuration

Back up your existing startup files, then copy or link:

| Repository file | Destination                    |
|-----------------|--------------------------------|
| `zsh/.zshenv`   | `~/.zshenv`                    |
| `zsh/.zshrc`    | `~/.config/zsh/.zshrc`         |
| `zsh/*.zsh`     | `~/.config/zsh/`               |

If you configure `XDG_CONFIG_HOME` or `ZDOTDIR`, adjust the destinations accordingly.

## Startup Behavior

### Environment bootstrap

`.zshenv` runs for every Zsh invocation, including scripts, so it stays minimal.

It:

- Sets XDG defaults when `HOME` is available
- Sets `ZDOTDIR` to `$XDG_CONFIG_HOME/zsh` when unset
- Adds `~/.local/bin` to `PATH` once, if the directory exists
- Preserves explicitly configured values

It does not create directories or load interactive integrations.

### Interactive initialization

`.zshrc` follows this sequence:

1. Check that the shell is interactive
2. Check `HETFS_ZSH_DISABLE`
3. Prevent repeat initialization
4. Load required modules: editor, options, history, and completion
5. Load optional aliases: eza, general, Git, Docker, and SSH
6. Initialize available integrations: Starship, zoxide, and fzf
7. Load optional plugins
8. Initialize the fallback prompt when needed

A required module that is missing, unreadable, or failing stops initialization. Missing optional modules are skipped. Optional module failures are reported without blocking subsequent modules.

## Core Features

### Editor

`editor.zsh` resolves `EDITOR` and `VISUAL` in this priority:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available command from `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, and `notepad`

A valid override sets both variables. Otherwise, existing values are preserved and missing values are filled.

The override accepts a command name or path:

```sh
export HETFS_EDITOR_OVERRIDE=nvim
```

When Neovim is selected and `vim` is not already defined, a `vim` alias is added.

### Shell options

The `options.zsh` module owns interactive shell options. It enables the following options by default:

| Option               | Effect                                        | Disable control                     |
|----------------------|-----------------------------------------------|-------------------------------------|
| `AUTO_CD`            | Change directory by entering its path         | `HETFS_ZSH_AUTO_CD=0`               |
| `NO_BEEP`            | Disable the terminal bell                     | `HETFS_ZSH_NO_BEEP=0`               |
| `NUMERIC_GLOB_SORT`  | Sort filenames numerically                    | `HETFS_ZSH_NUMERIC_GLOB_SORT=0`     |

Set a control to `0` before interactive initialization to disable its option. The default behavior is enabled.

### History

The `history.zsh` module is the single owner of Zsh history configuration.

Defaults are 100,000 entries in memory (`HISTSIZE`) and on disk (`SAVEHIST`). History is appended and shared across sessions, with consecutive duplicates and space-prefixed commands filtered.

Existing non-empty `HISTSIZE`, `SAVEHIST`, and `HISTFILE` values are preserved.

The history file is selected in this order:

1. An explicitly configured, non-empty `HISTFILE`
2. `$XDG_STATE_HOME/zsh/history`, if the directory already exists and is writable
3. `$HOME/.zsh_history`

Startup does not create the XDG state directory. Run `bash setup-zsh.sh` to provision it.

Set a history control to `0` to disable its corresponding default:

| Variable                          | Effect of `0`                        |
|-----------------------------------|--------------------------------------|
| `HETFS_ZSH_APPEND_HISTORY`        | Disable appending                    |
| `HETFS_ZSH_SHARE_HISTORY`         | Disable sharing between sessions     |
| `HETFS_ZSH_HIST_IGNORE_DUPS`      | Keep consecutive duplicates          |
| `HETFS_ZSH_HIST_IGNORE_SPACE`     | Record space-prefixed commands       |
| `HETFS_ZSH_HIST_EXPIRE_DUPS_FIRST`| Disable duplicate-first expiration   |
| `HETFS_ZSH_HIST_FIND_NO_DUPS`     | Show duplicates in searches          |
| `HETFS_ZSH_HIST_SAVE_NO_DUPS`     | Save duplicate entries               |

### Completion

Completion uses native `compinit` with menu selection and case-insensitive matching.

The completion dump file uses the XDG cache directory when it already exists and is writable. Otherwise, completion initializes without a dump file.

### Aliases

Alias modules follow the configuration ownership policy and preserve existing user definitions by default.

#### Directory listing

| Alias | With eza                              | Fallback                    |
|-------|---------------------------------------|-----------------------------|
| `ls`  | Listing with icons                    | Platform-aware color        |
| `ll`  | Detailed listing with Git status      | Detailed listing            |
| `la`  | Detailed listing with hidden entries  | Listing with hidden entries |
| `l`   | One entry per line                    | Compact listing             |

`..` and `...` move up one and two directories.

With eza, these additional helpers are available:

| Helper      | Purpose                                |
|-------------|----------------------------------------|
| `eza-ls`    | General listing                        |
| `lt`        | Depth-limited tree                     |
| `treeg`     | Git-aware tree                         |
| `llt`       | Sort by modification time              |
| `lls`       | Sort by size                           |
| `lsd`       | Directories only                       |
| `eza-info`  | Version and configuration details      |
| `eza-test`  | Diagnostic listing                     |

#### Git and Docker

Git shortcuts do not modify Git configuration.

Docker shortcuts cover containers, images, networks, volumes, Compose, contexts, and system operations.

#### SSH

The SSH module requires the OpenSSH client. It provides configurable defaults, completion for configured hosts, and helpers for:

- Connections and remote commands
- Key management and distribution
- Tunneling and SCP
- Host discovery
- SSH configuration inspection

`ssh-copy-id`, `ssh-agent`, `ssh-add`, and `scp` are optional.

Startup never starts an SSH agent, generates keys, edits SSH configuration, or opens connections.

## Integrations

### Zoxide

If `z` or `zi` is already defined, zoxide initialization is skipped.

| Command | Purpose                                            |
|---------|----------------------------------------------------|
| `za`    | Add a directory                                    |
| `zq`    | Query matches                                      |
| `zl`    | List matches                                       |
| `zr`    | Remove a directory                                 |
| `zc`    | Clear the database; requires a terminal and confirmation |

### fzf

Integration is generated by `fzf --zsh`, which requires fzf 0.48.0 or newer.

It is optional, checks for the executable, and initializes only once.

### Prompt

Starship is used only when installed, enabled, and successfully initialized.

Otherwise, `prompt.zsh` provides the native fallback prompt. The fallback leaves `RPROMPT` unchanged.

## Plugins

Plugins are optional and load in the current implementation order:

1. [zsh-vi-mode](https://github.com/jeffreytse/zsh-vi-mode)
2. [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
3. [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
4. [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)

The order reflects the current module implementation. Runtime validation is still required to confirm compatibility and interaction between plugins.

### Install

Keep directory names identical to repository names:

```bash
plugin_dir="${ZDOTDIR:-$HOME/.config/zsh}/plugins"
mkdir -p "$plugin_dir"

git clone https://github.com/jeffreytse/zsh-vi-mode \
  "$plugin_dir/zsh-vi-mode"

git clone https://github.com/zsh-users/zsh-autosuggestions \
  "$plugin_dir/zsh-autosuggestions"

git clone https://github.com/zsh-users/zsh-history-substring-search \
  "$plugin_dir/zsh-history-substring-search"

git clone https://github.com/zdharma-continuum/fast-syntax-highlighting \
  "$plugin_dir/fast-syntax-highlighting"
```

Restart Zsh to load the plugins.

### Update

Run:

```sh
zplugin-update
```

This executes `git pull --ff-only` in each installed plugin directory.

Updates never run automatically. Missing plugins are skipped, and one plugin's load failure does not block the others.

## Configuration Controls

Set configuration variables before `.zshrc` loads, for example in the environment or `.zshenv`.

### General

| Variable                          | Behavior                                                        |
|-----------------------------------|-----------------------------------------------------------------|
| `HETFS_ZSH_DISABLE`               | Skip interactive configuration; `.zshenv` still runs            |
| `HETFS_EDITOR_OVERRIDE`           | Select an editor                                                |
| `HETFS_ZSH_DISABLE_PROMPT`        | Disable the fallback prompt                                     |
| `HETFS_ZSH_PRESERVE_PROMPT`       | Keep an externally configured prompt                            |
| `HETFS_ZSH_DISABLE_STARSHIP`      | Disable Starship                                                |
| `HETFS_ZSH_DISABLE_ZOXIDE`        | Disable zoxide                                                  |
| `HETFS_ZSH_DISABLE_EZA`           | Disable eza integration                                         |
| `HETFS_ZSH_DISABLE_FZF`           | Disable fzf integration                                         |
| `HETFS_ZSH_AUTO_CD`               | Set to `0` to disable automatic directory changes               |
| `HETFS_ZSH_NO_BEEP`               | Set to `0` to retain the terminal bell                          |
| `HETFS_ZSH_NUMERIC_GLOB_SORT`     | Set to `0` to disable numeric glob sorting                      |

### History

History controls default to enabled. Set a variable to `0` to disable its corresponding behavior.

| Variable                          | Effect of `0`                        |
|-----------------------------------|--------------------------------------|
| `HETFS_ZSH_APPEND_HISTORY`        | Disable appending                    |
| `HETFS_ZSH_SHARE_HISTORY`         | Disable sharing between sessions     |
| `HETFS_ZSH_HIST_IGNORE_DUPS`      | Keep consecutive duplicates          |
| `HETFS_ZSH_HIST_IGNORE_SPACE`     | Record space-prefixed commands       |
| `HETFS_ZSH_HIST_EXPIRE_DUPS_FIRST`| Disable duplicate-first expiration   |
| `HETFS_ZSH_HIST_FIND_NO_DUPS`     | Show duplicates in searches          |
| `HETFS_ZSH_HIST_SAVE_NO_DUPS`     | Save duplicate entries               |

## Ownership and Scope

**HETFS owns:**

- The modules in `zsh/`
- The `setup-zsh.sh` provisioning script
- The aliases, functions, and shell-side integrations provided by these modules

**HETFS does not own:**

- Application or terminal configuration
- Package management
- Plugin installation and maintenance
- System-wide shell settings
- User-managed configuration outside the repository's ownership

Optional integrations configure the current shell session. They do not install, update, or modify the external applications they integrate with.

## Development and Validation

Run these commands from the repository root.

### Syntax checks

```bash
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc

find zsh -type f -name '*.zsh' -print0 |
  xargs -0 -r -n 1 zsh -n

bash -n setup-zsh.sh
bash -n tests/zsh/test-startup.sh
```

### Startup regression tests

```bash
bash tests/zsh/test-startup.sh
```

Syntax checks do not establish runtime correctness. Also validate:

- Interactive and non-interactive startup, including the disable switch
- Required and optional module loading
- Failure isolation and repeat sourcing
- Preservation of user settings and history values
- Shell-option and history defaults and opt-outs
- History file selection and migration
- Completion cache handling
- Prompt ownership and fallback behavior
- Plugin initialization order and compatibility

Record actual test results, including skipped tests and unavailable dependencies. Do not report unexecuted checks as passing.

## Design Principle

> Keep startup predictable. Keep modules focused. Preserve native behavior. Keep external dependencies independent.
