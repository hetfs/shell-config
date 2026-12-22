# HETFS Zsh

This directory contains the native Zsh implementation for HETFS Shell Config.

## Startup files

| Repository file | Runtime destination | Responsibility |
| --- | --- | --- |
| `.zshenv` | `~/.zshenv` | Lightweight environment bootstrap |
| `.zshrc` | `$ZDOTDIR/.zshrc` | Interactive entry point |
| `options.zsh` | `$ZDOTDIR/options.zsh` | Core shell options |
| `history.zsh` | `$ZDOTDIR/history.zsh` | History behavior |
| `completion.zsh` | `$ZDOTDIR/completion.zsh` | Native completion initialization |

The bootstrap sets XDG base directories only when they are not already defined. It preserves an existing `ZDOTDIR`; otherwise, it defaults to `$XDG_CONFIG_HOME/zsh`.

The repository does not provide a deployment mechanism yet. Files must be made available at their runtime destinations through an explicitly managed symlink or copy workflow.

## Startup contract

- `.zshenv` remains lightweight and applies to interactive and non-interactive Zsh processes.
- Interactive behavior loads only from `.zshrc`.
- Startup does not install, update, download, or execute remote code.
- Startup does not create directories or modify persistent system configuration.
- Existing XDG variables, `ZDOTDIR`, and unrelated `PATH` entries are preserved.
- Optional external tools are not required by core configuration.
- Set `HETFS_ZSH_DISABLE=1` before starting Zsh to skip the interactive configuration.

## Current implementation scope

The initial foundation includes environment bootstrap, core shell options, history, and native completion.

Prompt engines, plugins, fuzzy-finder bindings, navigation tools, aliases, and other external integrations are deferred until their individual contracts and tests are implemented.
