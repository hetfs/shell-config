# HETFS Shell Config: Zsh

A modular, predictable interactive Zsh environment with native configuration, optional integrations, and user-owned customization.

## Requirements

| Requirement | Details |
| --- | --- |
| Zsh | Required |
| Home directory | Required for default configuration paths |
| Git | Needed only to install or update plugins |

External applications and plugins are optional and are skipped when unavailable or disabled.

## Directory Structure

```text
zsh/
├── .zshenv
├── .zshrc
├── editor.zsh
├── options.zsh
├── history.zsh
├── completion.zsh
├── aliases.zsh
├── eza-aliases.zsh
├── git-aliases.zsh
├── docker-aliases.zsh
├── ssh-aliases.zsh
├── starship.zsh
├── zoxide.zsh
├── fzf.zsh
├── plugins.zsh
└── prompt.zsh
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

## Startup Behavior

### Environment Bootstrap

`.zshenv` runs for every Zsh invocation, including non-interactive shells. It:

- Sets XDG directory defaults when `HOME` is available
- Sets `ZDOTDIR` to the XDG Zsh directory if unset
- Adds `~/.local/bin` to `PATH` if the directory exists
- Preserves explicitly configured values
- Creates no directories and performs no network operations

### Interactive Initialization

`.zshrc` loads in this order:

1. Verify that the shell is interactive.
2. Check the global disable switch.
3. Load core modules: editor, options, history, completion.
4. Load aliases: eza, general, Git, Docker, SSH.
5. Initialize integrations: Starship, zoxide, fzf.
6. Load plugins.
7. Initialize the native fallback prompt.
8. Remove temporary loader functions.

Editor preferences are set first. eza loads before the general aliases so it can own the listing commands.

## Core Features

### Editor

`editor.zsh` exports `EDITOR` and `VISUAL`, choosing in this order:

1. A valid `HETFS_EDITOR_OVERRIDE`
2. An existing `VISUAL`
3. An existing `EDITOR`
4. The first available fallback: `nvim`, `vim`, `vi`, `code`, `codium`, `nano`, `micro`, `notepad++`, `notepad`

A valid override sets both variables. Otherwise, existing values are preserved and missing ones filled. When Neovim is selected and `vim` is not defined, a `vim` alias is added.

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
- Shared and appended across sessions
- Duplicates and commands starting with a space are filtered
- Duplicates are managed when limits are reached

History is stored in `$XDG_STATE_HOME/zsh/history` if that directory exists and is writable, otherwise in `~/.zsh_history`.

### Completion

`compinit` provides menu selection and case-insensitive matching. Previously initialized completion is respected, and state is cached in the XDG cache directory when writable. SSH host completion is registered afterward.

## Aliases

Alias modules provide shell shortcuts only. Existing user-defined commands, functions, and aliases are preserved.

### General and eza

| Alias | With eza | Fallback |
| --- | --- | --- |
| `ls` | Listing with icons | Platform-aware color |
| `ll` | Detailed with Git status | Detailed |
| `la` | Detailed, including hidden | Include hidden |
| `l` | One entry per line | Compact |

`aliases.zsh` also provides `..` and `...` for moving up directories.

| eza helper | Purpose |
| --- | --- |
| `eza-ls` | General listing |
| `lt` | Depth-limited tree |
| `treeg` | Git-aware tree |
| `llt` | Sort by modification time |
| `lls` | Sort by size |
| `lsd` | Directories only |
| `eza-info` | Executable, version, and configuration details |
| `eza-test` | Listing with diagnostic options |

### Git and Docker

- **Git:** Shortcuts only, with no changes to Git configuration, pager, or editor settings.
- **Docker:** Containers, images, networks, volumes, Compose, contexts, and system operations.

### SSH

Requires the OpenSSH client. It provides:

- Configurable defaults and a wrapper that applies them
- Connection shortcuts and checks
- Public-key distribution, remote commands, tunneling, and SCP helpers
- Effective configuration inspection and host discovery
- Agent and key management
- Completion for supported helpers

`ssh-copy-id`, `ssh-agent`, `ssh-add`, and `scp` are optional. Startup never starts an agent, generates keys, edits SSH configuration, or opens connections.

## Zoxide

Existing `z` and `zi` definitions are preserved.

| Command | Purpose |
| --- | --- |
| `za` | Add a directory |
| `zq` | Query matches |
| `zl` | List matches |
| `zr` | Remove a directory |
| `zc` | Clear the database (interactive confirmation required) |

## Prompt

Starship initializes first. It is marked as the active prompt engine only if it is enabled, installed, and initializes successfully. Otherwise, the native prompt is used. The native prompt does not modify `RPROMPT`.

## Plugins

Plugins load after integrations and before the fallback prompt:

| Order | Plugin |
| --- | --- |
| 1 | [`zsh-autosuggestions`](https://github.com/zsh-users/zsh-autosuggestions) |
| 2 | [`zsh-history-substring-search`](https://github.com/zsh-users/zsh-history-substring-search) |
| 3 | [`zsh-vi-mode`](https://github.com/jeffreytse/zsh-vi-mode) |
| 4 | [`fast-syntax-highlighting`](https://github.com/zdharma-continuum/fast-syntax-highlighting) |

`fast-syntax-highlighting` loads last because it integrates with Zsh's line editor and widgets.

### Installation

Install plugins manually. Directory names must match repository names.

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

This runs `git pull --ff-only` in each installed plugin repository. Updates never run automatically. Missing plugins are skipped, and unreadable entry points are reported without blocking startup.

## Configuration Controls

| Variable | Behavior when set |
| --- | --- |
| `HETFS_ZSH_DISABLE` | Skip the interactive configuration (any non-empty value) |
| `HETFS_EDITOR_OVERRIDE` | Use the specified editor, if it resolves |
| `HETFS_ZSH_DISABLE_PROMPT` | Disable the native prompt |
| `HETFS_ZSH_DISABLE_STARSHIP` | Disable Starship |
| `HETFS_ZSH_DISABLE_ZOXIDE` | Disable zoxide |
| `HETFS_ZSH_DISABLE_EZA` | Disable eza integration |
| `HETFS_ZSH_PRESERVE_PROMPT` | Keep an externally configured prompt |

```zsh
export HETFS_ZSH_DISABLE_EZA=1
unset HETFS_ZSH_DISABLE_EZA   # restore the default
```

## Ownership and Scope

HETFS owns `zsh/.zshenv`, `zsh/.zshrc`, `zsh/*.zsh`, and its shell-side integrations.

It does not own external application or terminal configuration, plugin installation or package management, or system-wide shell configuration. Plugins remain independently maintained upstream projects.

## Development and Validation

```zsh
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc
find zsh -type f -name '*.zsh' -print0 | xargs -0 -r -n 1 zsh -n
```

Changes must preserve:

- Native startup and completion behavior
- Separation of bootstrap and interactive initialization
- Required and optional module boundaries
- Repeat-sourcing safety
- User commands, aliases, editor preferences, and configuration
- Starship and native prompt coordination
- Plugin load order
- No automatic installation or network access during startup

Run the Zsh startup regression suite when the project has it enabled.

## Design Principle

> Keep startup predictable. Keep modules focused. Preserve native behavior. Keep external dependencies independent.
