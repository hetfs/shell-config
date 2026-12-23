# HETFS Zsh

Native Zsh configuration for HETFS Shell Config.

## Files

| File | Responsibility |
| --- | --- |
| `.zshenv` | Environment bootstrap |
| `.zshrc` | Interactive configuration and module loading |
| `options.zsh` | Shell options |
| `history.zsh` | Command history |
| `completion.zsh` | Native completion |
| `prompt.zsh` | Native fallback prompt |
| `starship.zsh` | Starship prompt integration |
| `zoxide.zsh` | Directory navigation |
| `fzf.zsh` | Fuzzy finder integration |
| `plugins.zsh` | Optional plugin loading and update command |
| `eza-aliases.zsh` | eza aliases |
| `git-aliases.zsh` | Git aliases |
| `docker-aliases.zsh` | Docker aliases |
| `ssh-aliases.zsh` | SSH aliases, helpers, and host completion |

## Startup Behavior

The configuration loads in this order:

1. Verify that the shell is interactive.
2. Check the global disable switch.
3. Load the required core modules.
4. Load the optional application aliases.
5. Initialize the optional external-tool integrations.
6. Load the optional Zsh plugins.
7. Initialize the native fallback prompt.
8. Remove the temporary module-loader functions.

Startup never installs dependencies or requires network access.

## Core Features

### Shell Options

| Option | Effect |
| --- | --- |
| `AUTO_CD` | Change directories by entering a path |
| `NO_BEEP` | Disable the terminal bell |
| `NUMERIC_GLOB_SORT` | Sort filenames numerically |

### History

- Up to 100,000 entries in memory and 100,000 saved to disk
- Shared and appended across sessions
- Duplicates and commands with a leading space are filtered
- Stored in the XDG state directory when available, otherwise in `~/.zsh_history`

### Completion

Native completion is initialized with `compinit`, with menu selection and case-insensitive matching enabled.

The SSH module registers host completion for its helper commands after native completion is initialized.

### Prompt

Starship is initialized before the native prompt module. If it initializes successfully, it becomes the active prompt. Otherwise, the lightweight native prompt serves as a fallback.

The native prompt does not modify `RPROMPT`.

## Integrations

Each integration loads only when its executable is available.

| Module | Requires | Provides |
| --- | --- | --- |
| `starship.zsh` | `starship` | Starship prompt |
| `zoxide.zsh` | `zoxide` | Directory navigation |
| `fzf.zsh` | `fzf` | Fuzzy finding |
| `eza-aliases.zsh` | `eza` | eza command aliases |
| `ssh-aliases.zsh` | `ssh` | Defaults, connection and port-forwarding helpers, agent utilities, and host completion |

## Aliases

- **Git:** Shell aliases only. They do not modify your Git configuration.
- **Docker:** Containers, images, networks, volumes, Compose, contexts, and system operations.
- **SSH:** Connection shortcuts and helpers for common workflows.
- **eza:** Aliases for file listing.

## Plugins

Plugins are optional. They load after the application integrations and before the native fallback prompt, in this order:

| Order | Plugin |
| --- | --- |
| 1 | [`zsh-autosuggestions`](https://github.com/zsh-users/zsh-autosuggestions) |
| 2 | [`zsh-history-substring-search`](https://github.com/zsh-users/zsh-history-substring-search) |
| 3 | [`zsh-vi-mode`](https://github.com/jeffreytse/zsh-vi-mode) |
| 4 | [`fast-syntax-highlighting`](https://github.com/zdharma-continuum/fast-syntax-highlighting) |

`fast-syntax-highlighting` loads last because it integrates with Zsh's line editor and other interactive widgets.

### Plugin Directory

The default location is `${ZDOTDIR:-$HOME/.config/zsh}/plugins`. Each plugin directory must match its repository name:

```text
~/.config/zsh/
└── plugins/
    ├── zsh-autosuggestions/
    ├── zsh-history-substring-search/
    ├── zsh-vi-mode/
    └── fast-syntax-highlighting/
```

### Installation

Plugins must be installed manually:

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

This runs `git pull --ff-only` in each installed plugin repository. It requires Git and an existing plugin directory. Updates never run automatically.

Missing plugin directories are skipped. A missing or unreadable entry point is reported without blocking the rest of the configuration.

## Configuration Controls

Set a variable to `1` to enable its behavior.

| Variable | Behavior |
| --- | --- |
| `HETFS_ZSH_DISABLE` | Skip the HETFS interactive configuration |
| `HETFS_ZSH_DISABLE_PROMPT` | Disable the native prompt |
| `HETFS_ZSH_DISABLE_STARSHIP` | Disable Starship initialization |
| `HETFS_ZSH_PRESERVE_PROMPT` | Preserve an externally configured prompt |

## Scope

This directory owns native Zsh configuration and shell-side integrations.

It does **not** own:

- External application configuration
- Plugin installation or package management
- Plugin updates during shell startup
- System-wide shell configuration

External tools and plugins are independently maintained dependencies.
