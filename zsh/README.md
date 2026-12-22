# HETFS Zsh

Native Zsh configuration for the HETFS Shell Config.

## Files

| File | Responsibility |
|---|---|
| `.zshenv` | Environment bootstrap |
| `.zshrc` | Interactive configuration |
| `options.zsh` | Shell options |
| `history.zsh` | Command history |
| `completion.zsh` | Native completion |
| `prompt.zsh` | Starship initialization |
| `zoxide.zsh` | Zoxide integration |
| `fzf.zsh` | fzf integration |
| `eza-aliases.zsh` | eza aliases |
| `git-aliases.zsh` | Git aliases |
| `docker-aliases.zsh` | Docker aliases |
| `plugins.zsh` | Plugin loading and update function |

## Shell Options

The configuration enables:

- Automatic directory changes (`AUTO_CD`)
- Disabled terminal bell (`NO_BEEP`)
- Numeric filename sorting (`NUMERIC_GLOB_SORT`)

## History

History is configured with:

- Maximum history size: 100,000 entries
- Maximum saved history: 100,000 entries
- Shared and appended history
- Duplicate and leading-space filtering
- XDG state directory when available; otherwise `~/.zsh_history`

## Completion

Native Zsh completion uses `compinit`.

Completion styles enable menu selection and case-insensitive matching.

## Integrations

| Module | Integration |
|---|---|
| `prompt.zsh` | Starship |
| `zoxide.zsh` | Directory navigation |
| `fzf.zsh` | Fuzzy finder |
| `eza-aliases.zsh` | eza command aliases |
| `git-aliases.zsh` | Git command aliases |
| `docker-aliases.zsh` | Docker command aliases |

Starship, zoxide, and fzf initialization is conditional on the corresponding executable being available.

The eza aliases are defined only when eza is available.

## Plugins

`plugins.zsh` contains the plugin loader and the `zplugin-update` function.

The configured plugins are:

- `zsh-autosuggestions` — [Repository](https://github.com/zsh-users/zsh-autosuggestions)[reference:0]
- `zsh-history-substring-search` — [Repository](https://github.com/zsh-users/zsh-history-substring-search)
- `zsh-vi-mode` — [Repository](https://github.com/jeffreytse/zsh-vi-mode)[reference:2]
- `fast-syntax-highlighting` — [Repository](https://github.com/zdharma-continuum/fast-syntax-highlighting)[reference:3]

**Current status:** `plugins.zsh` is not yet sourced by `.zshrc`. Plugin initialization and `zplugin-update` are therefore not part of the active interactive configuration.

## Aliases

Aliases are defined in separate native Zsh modules:

- `eza-aliases.zsh`
- `git-aliases.zsh`
- `docker-aliases.zsh`

Git aliases are shell aliases and do not modify Git configuration.

Docker aliases cover containers, images, networks, volumes, Compose, contexts, and system operations.
