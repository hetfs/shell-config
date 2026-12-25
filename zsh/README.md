# HETFS Shell Config: Zsh

Part of [HETFS Shell Config](../README.md). **Status: In progress.** This implementation has not been validated on all target platforms.

An interactive Zsh environment with modular configuration, safe initialization, optional plugins, and optional tool integrations.

## Requirements

- Zsh 5.0 or newer
- Bash (used by `setup-zsh.sh` and the validation scripts)
- Git (only if you install plugins)
- `$HOME` set to a writable directory

External tools (`eza`, `fzf` 0.48.0+, `zoxide`, `starship`, `git`, `docker`, `ssh`) are optional. Missing tools are detected and skipped; unrelated configuration is not affected.

## Install

**Deployment replaces existing files.** In particular, `~/.zshenv` is overwritten — read the script before running it, and back up first.

Run from the repository root:

```bash
(
  set -e

  # 1. Back up existing configuration
  backup="$HOME/zsh-backup-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup"
  [ ! -e ~/.zshenv ] || cp -p ~/.zshenv "$backup/"
  [ ! -d ~/.config/zsh ] || cp -Rp ~/.config/zsh "$backup/"

  # 2. Create the history state directory (never overwrites history)
  bash setup-zsh.sh

  # 3. Deploy
  mkdir -p ~/.config/zsh
  cp zsh/.zshenv ~/.zshenv
  cp zsh/.zshrc zsh/*.zsh ~/.config/zsh/
)
```

Notes:

- **Deployment copies into `~/.config/zsh`**, not relative to the repository. If you set `XDG_CONFIG_HOME` or `ZDOTDIR`, adjust the destination paths accordingly.
- **`local.zsh` is not overwritten.** Deployment copies only `zsh/*.zsh` files that exist in the repository, so a pre-existing `~/.config/zsh/local.zsh` is preserved.
- **`~/.zshenv` is replaced unconditionally.** This file is read by *every* Zsh invocation — interactive or not — so review the repository's `zsh/.zshenv` before deploying.

### Verify

Open a new interactive shell and confirm startup produces no errors:

```bash
zsh -i -c 'echo "loaded OK"' 2>&1
```

You should see `loaded OK` and no `HETFS Zsh:` error lines. If not:

- Confirm `~/.config/zsh/.zshrc` exists and is readable.
- Confirm `~/.config/zsh/` contains the required modules (`editor.zsh`, `options.zsh`, `history.zsh`, `completion.zsh`, `prompt.zsh`).
- Are `HETFS_ZSH_DISABLE` or `ZSHRC_DISABLE` set in your environment?

## Customization

Put overrides in:

```text
${ZDOTDIR:-$HOME/.config/zsh}/local.zsh
```

This file is optional. It loads **after** all HETFS modules, and deployment does not overwrite it.

`local.zsh` can override HETFS definitions regardless of `HETFS_CONFIG_PRECEDENCE` — a known divergence from the ownership policy (see [Known issues](#known-issues)).

## Configuration Precedence

`HETFS_CONFIG_PRECEDENCE` controls how HETFS handles conflicts with existing aliases and functions defined before `.zshrc` loads:

- `user` (default): keep existing definitions.
- `hetfs`: replace them with the HETFS definitions.

Implemented in the general, Git, and eza alias modules. Coverage outside those modules is unverified — see [Known issues](#known-issues).

See the [Configuration Contract](../docs/architecture/configuration-contract.md) (**Proposed**) for the full policy.

## Controls

Set these **before** `.zshrc` loads. Setting them in `local.zsh` is too late for the required phases of initialization — `local.zsh` runs last.

| Variable | Effect |
|---|---|
| `HETFS_ZSH_DISABLE=1` | Skip interactive setup |
| `HETFS_EDITOR_OVERRIDE` | Set the editor |
| `HETFS_ZSH_DISABLE_PROMPT=1` | Disable the native fallback prompt (does not affect Starship) |
| `HETFS_ZSH_DISABLE_STARSHIP=1`, `_ZOXIDE`, `_EZA`, `_FZF` | Disable an individual integration |
| `HETFS_ZSH_PRESERVE_PROMPT=1` | Keep an existing `PROMPT` |
| `HETFS_ZSH_AUTO_CD=0`, `_NO_BEEP=0`, `_NUMERIC_GLOB_SORT=0` | Disable a shell option |
| `HETFS_ZSH_APPEND_HISTORY=0`, `_SHARE_HISTORY=0` | Disable history appending or sharing |
| `HETFS_ZSH_HIST_IGNORE_DUPS=0`, `_IGNORE_SPACE`, `_EXPIRE_DUPS_FIRST`, `_FIND_NO_DUPS`, `_SAVE_NO_DUPS` | Disable a history option |

## Features

| Area | Included |
|---|---|
| History | 100,000 entries. Uses `HISTFILE`, then the XDG state directory, then `~/.zsh_history` |
| Aliases | File listing (`eza` with fallbacks), Git, Docker, SSH |
| Integrations | zoxide, fzf 0.48.0+ |
| Prompt | Starship with a native fallback. `HETFS_ZSH_PROMPT_ENGINE` (`native` or `starship`) tracks ownership and is managed by the prompt modules |
| Plugins | Optional — see [Plugins](#plugins) |

## Plugins

Plugin support is optional. Plugins are cloned into `${ZDOTDIR:-$HOME/.config/zsh}/plugins/` and picked up by `.zshrc` on the next shell start.

From the repository root:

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

Notes:

- **Restart Zsh** to load newly cloned plugins.
- **`zplugin-update`** (a shell function defined by the plugin module) pulls updates for any installed plugin.
- **Plugin compatibility is not fully validated.** Precedence and update behavior need runtime tests — see [Known issues](#known-issues).

## Uninstall

1. Remove the `~/.config/zsh/` directory, or remove only the files deployed from this repository (`.zshrc` and the `.zsh` module files) while keeping `local.zsh` if you want to preserve it.
2. Restore `~/.zshenv` from your backup (`~/zsh-backup-*/`).
3. Remove `${ZDOTDIR:-$HOME/.config/zsh}/plugins/` if you no longer want the plugins.
4. Restore or remove the history state directory created by `setup-zsh.sh` if desired.

HETFS itself writes only within `~/.config/zsh`, `~/.zshenv`, and the history state directory. The `setup-zsh.sh` script is the only component that creates new directories outside those paths.

## Development

### Module rules

Contributors adding or modifying modules must follow the same rules as the Bash implementation:

- One responsibility per `.zsh` file
- Check dependencies before use
- No installation, network access, or directory creation during startup
- Safe to source repeatedly
- Respect the ownership contract — see [Repository Boundaries](../docs/architecture/repository-boundaries.md)

### Module resolution

Zsh modules resolve from `${ZDOTDIR:-$HOME/.config/zsh}`, **not** relative to the sourced file. This differs from the Bash implementation, where modules resolve relative to `bash/.bashrc`. Deployment therefore copies files rather than source-from-repo, and cannot be replaced with a symlink.

### Validation

`script` (util-linux) is required for the interactive startup tests. Run from the repository root:

```bash
set -euo pipefail

for f in zsh/.zshenv zsh/.zshrc zsh/*.zsh; do
  zsh -n "$f"
done

bash -n setup-zsh.sh
bash -n tests/zsh/test-startup.sh

bash tests/zsh/test-startup.sh
```

All steps must pass.

> **Note:** A skipped test (exit status 77, meaning Zsh is missing from the environment) **counts as a failure** in this flow. If you are running in an environment without Zsh, install it or run validation on a host that has it.

Startup order and failure behavior: [Startup Lifecycle](../docs/architecture/startup-lifecycle.md) (**Proposed**).

## Known issues

- **Precedence coverage is partial.** `HETFS_CONFIG_PRECEDENCE` is implemented in the general, Git, and eza alias modules. Coverage in other modules has not been verified.
- **`local.zsh` vs. ownership policy.** `local.zsh` currently overrides HETFS definitions even under `HETFS_CONFIG_PRECEDENCE=hetfs`, which contradicts the ownership policy in the Configuration Contract. The design is undecided.
- **No early-controls file.** There is no user-owned file that runs before `.zshrc` to set `HETFS_ZSH_DISABLE`, `HETFS_CONFIG_PRECEDENCE`, and other controls. Users must set them in `~/.zshenv` or the calling environment.
- **Plugin validation incomplete.** Plugin compatibility, precedence behavior, and `zplugin-update` need runtime tests.
- **Platform validation pending.** The Zsh implementation has not been validated on macOS or on all Linux distributions.

## References

- [Root README](../README.md)
- [Configuration Contract](../docs/architecture/configuration-contract.md) — **Proposed**
- [Startup Lifecycle](../docs/architecture/startup-lifecycle.md) — **Proposed**
- [Repository Boundaries](../docs/architecture/repository-boundaries.md)
- [Feature Parity](../docs/PARITY.md)
