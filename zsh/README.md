# HETFS Shell Config: Zsh

Install, configure and validate the HETFS interactive Zsh environment.

## Requirements

- Zsh and a home directory
- Bash, for `setup-zsh.sh`
- Git, for plugins

External tools and plugins are optional. Missing ones are skipped.

## Install

Run from the repository root. Deployment replaces existing files.

```bash
(
  set -e

  # Create the history state directory (never overwrites history)
  bash setup-zsh.sh

  # Back up
  backup="$HOME/zsh-backup-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup"
  [ ! -e ~/.zshenv ] || cp -p ~/.zshenv "$backup/"
  [ ! -d ~/.config/zsh ] || cp -Rp ~/.config/zsh "$backup/"

  # Deploy
  mkdir -p ~/.config/zsh
  cp zsh/.zshenv ~/.zshenv
  cp zsh/.zshrc zsh/*.zsh ~/.config/zsh/
)
```

Adjust the paths if you set `XDG_CONFIG_HOME` or `ZDOTDIR`.

## Customization

Put overrides in `${ZDOTDIR:-$HOME/.config/zsh}/local.zsh`. It loads after HETFS modules and deployment does not overwrite it.

It can override HETFS definitions regardless of `HETFS_CONFIG_PRECEDENCE`.

## Configuration Precedence

`HETFS_CONFIG_PRECEDENCE` handles conflicts with existing aliases and functions:

- `user` (default): keep the existing definitions.
- `hetfs`: use the HETFS definitions.

It is implemented in the general, Git and eza alias modules. See the [Configuration Contract](../docs/architecture/configuration-contract.md) (Proposed).

## Controls

Set these before `.zshrc` loads. `local.zsh` is too late.

| Variable | Effect |
|---|---|
| `HETFS_ZSH_DISABLE=1` | Skip interactive setup |
| `HETFS_EDITOR_OVERRIDE` | Choose the editor |
| `HETFS_ZSH_DISABLE_PROMPT=1` | Disable the native fallback prompt (not necessarily Starship) |
| `HETFS_ZSH_DISABLE_{STARSHIP,ZOXIDE,EZA,FZF}` | Disable a feature |
| `HETFS_ZSH_PRESERVE_PROMPT` | Keep an existing prompt |
| `HETFS_ZSH_{AUTO_CD,NO_BEEP,NUMERIC_GLOB_SORT}=0` | Disable a shell option |
| `HETFS_ZSH_{APPEND,SHARE}_HISTORY=0` | Disable appending or sharing |
| `HETFS_ZSH_HIST_{IGNORE_DUPS,IGNORE_SPACE,EXPIRE_DUPS_FIRST,FIND_NO_DUPS,SAVE_NO_DUPS}=0` | Disable a history option |

## Features

- **History:** 100,000 entries. Uses `HISTFILE`, then the XDG state directory, then `~/.zsh_history`.
- **Aliases:** listing (eza with fallbacks), Git, Docker and SSH.
- **Integrations:** zoxide and fzf 0.48.0+.
- **Prompt:** Starship, with a native fallback. `HETFS_ZSH_PROMPT_ENGINE` (`native` or `starship`) tracks ownership and is managed by the prompt modules.

## Plugins

```bash
(
  set -e
  plugin_dir="${ZDOTDIR:-$HOME/.config/zsh}/plugins"
  mkdir -p "$plugin_dir"
  for repo in \
    jeffreytse/zsh-vi-mode \
    zsh-users/zsh-autosuggestions \
    zsh-users/zsh-history-substring-search \
    zdharma-continuum/fast-syntax-highlighting
  do
    path_="$plugin_dir/${repo##*/}"
    [ -d "$path_" ] || git clone "https://github.com/$repo" "$path_"
  done
)
```

Restart Zsh to load them. Update with `zplugin-update`.

## Validation

```bash
(
  failed=0
  for f in zsh/.zshenv zsh/.zshrc zsh/*.zsh; do
    zsh -n "$f" || { echo "FAIL: $f" >&2; failed=1; }
  done
  bash -n setup-zsh.sh || failed=1
  bash -n tests/zsh/test-startup.sh || failed=1
  bash tests/zsh/test-startup.sh || failed=1
  exit "$failed"
)
```

Interactive tests need `script`. A skipped test (status 77, Zsh missing) also counts as a failure here.

Startup order and failure behavior: [Startup Lifecycle](../docs/architecture/startup-lifecycle.md) (Proposed).

## Unresolved

- Precedence coverage outside the three alias modules is unverified.
- How `local.zsh` overrides fit the ownership policy is undecided.
- No persistent, user-owned file exists for early controls.
- Plugin compatibility, precedence and `zplugin-update` need runtime tests.
