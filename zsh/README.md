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
| `prompt.zsh` | Starship initialization |
| `zoxide.zsh` | Zoxide integration |
| `fzf.zsh` | fzf integration |
| `eza-aliases.zsh` | eza aliases |
| `git-aliases.zsh` | Git aliases |
| `docker-aliases.zsh` | Docker aliases |
| `ssh-aliases.zsh` | SSH aliases, helpers, and host completion |
| `plugins.zsh` | Inactive plugin loader and update function |

## Shell Options

The configuration enables:

- Automatic directory changes (`AUTO_CD`)
- Disabled terminal bell (`NO_BEEP`)
- Numeric filename sorting (`NUMERIC_GLOB_SORT`)

## History

History is configured with:

- Maximum history size: 100,000 entries
- Maximum saved history: 100,000 entries
- Shared, appended history
- Duplicate and leading-space filtering
- XDG state directory when available; otherwise `~/.zsh_history`

## Completion

Native Zsh completion is initialized with `compinit`.

Completion styles enable menu selection and case-insensitive matching.

The SSH module registers host completion for its supported helper commands after native completion has been initialized.

## Integrations

| Module | Integration |
| --- | --- |
| `prompt.zsh` | Starship prompt |
| `zoxide.zsh` | Directory navigation |
| `fzf.zsh` | Fuzzy finder |
| `eza-aliases.zsh` | eza command aliases |
| `git-aliases.zsh` | Git command aliases |
| `docker-aliases.zsh` | Docker command aliases |
| `ssh-aliases.zsh` | SSH command aliases and helpers |

Starship, zoxide, and fzf are initialized only when the corresponding executable is available.

The eza aliases are defined only when `eza` is available.

The SSH module loads only when the `ssh` executable is available. It provides SSH defaults, connection helpers, port-forwarding helpers, agent utilities, and host completion.

## Plugins

`plugins.zsh` contains the plugin loader and the `zplugin-update` function.

The configured plugins are:

- `zsh-autosuggestions` — https://github.com/zsh-users/zsh-autosuggestions
- `zsh-history-substring-search` — https://github.com/zsh-users/zsh-history-substring-search
- `zsh-vi-mode` — https://github.com/jeffreytse/zsh-vi-mode
- `fast-syntax-highlighting` — https://github.com/zdharma-continuum/fast-syntax-highlighting

**Current status:** `plugins.zsh` is not sourced by `.zshrc`. Plugin initialization and `zplugin-update` are therefore not part of the active interactive configuration.

## Aliases

Aliases and helpers are defined in separate native Zsh modules:

- `eza-aliases.zsh`
- `git-aliases.zsh`
- `docker-aliases.zsh`
- `ssh-aliases.zsh`

Git aliases are shell aliases and do not modify Git configuration.

Docker aliases cover containers, images, networks, volumes, Compose, contexts, and system operations.

SSH aliases provide connection shortcuts and supporting helpers for common SSH workflows.
