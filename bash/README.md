# HETFS Shell Config: Bash

Part of [HETFS Shell Config](../README.md). **Status: In progress.** This implementation has not been validated on all target platforms.

An interactive Bash environment with modular configuration, safe initialization, and optional tool integrations.

## Requirements

- Bash 4.4 or newer
- Linux, macOS, WSL, or MSYS
- `$HOME` set to a writable directory

External tools (`eza`, `fzf`, `zoxide`, `starship`, `git`, `docker`, `ssh`) are optional. Missing tools are detected and skipped; unrelated configuration is not affected.

The macOS system Bash is 3.2 and is **not supported**. See [macOS](#macos) for upgrade instructions.

## Install

1. Place this repository in a stable location (for example, `~/dev/shell-config`).
2. Back up your current Bash configuration:
   ```bash
   cp ~/.bashrc ~/.bashrc.backup
   ```
3. Add the following line to `~/.bashrc`, replacing `$HOME/dev/shell-config` with the actual path:
   ```bash
   source "$HOME/dev/shell-config/bash/.bashrc"
   ```

**Do not copy or symlink** the repository files into place. HETFS modules resolve paths relative to the sourced file, so copying breaks module loading.

> **Note:** `bash/.bashrc` is the project's entry point, not your `~/.bashrc`. Your `~/.bashrc` sources the project's `.bashrc`.

### Verify

Open a new interactive shell and confirm the file loads without errors:

```bash
source ~/.bashrc && echo "loaded OK"
```

If you see no output or an error, check:

- Is `~/.bashrc` actually being read? On macOS, Terminal.app opens login shells, which read `~/.bash_profile` instead. If you use macOS Terminal, add the `source` line to `~/.bash_profile` or ensure it chains to `~/.bashrc`.
- Is the path in the `source` line correct?
- Are `HETFS_BASH_DISABLE` or `BASHRC_DISABLE` set in your environment?

### macOS

The macOS system Bash (3.2) is too old for this configuration. The setup script upgrades Bash via Homebrew and updates your login shell.

Run it as your normal user — **do not use `sudo`**. From the repository root:

```bash
bash scripts/macos/setup-bash.sh
```

The script:

- Installs or upgrades Bash via Homebrew
- Adds the new Bash to `/etc/shells` (uses `sudo` for this step only)
- Adds a `HETFS macOS Bash` block to your shell profile (backs up the original)
- Changes your login shell with `chsh`

**This modifies system state.** To reverse it:

```bash
chsh -s /bin/zsh   # or your previous shell
```

Then remove the `/etc/shells` entry for the Homebrew Bash path and delete the `HETFS macOS Bash` block from your shell profile.

## Customization

Put your overrides in:

```text
${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash
```

This file is optional. It loads **after** all HETFS modules, so its settings take precedence regardless of `HETFS_CONFIG_PRECEDENCE`.

Example:

```bash
# Override the editor
export EDITOR=vim

# Add a personal alias
alias ll='eza -la'
```

## Controls

Set these in `~/.bashrc` **before** the HETFS `source` line. Any non-empty value enables the control.

| Variable | Effect |
|---|---|
| `HETFS_BASH_DISABLE` or `BASHRC_DISABLE` | Skip HETFS setup entirely (equivalent — either disables) |
| `HETFS_CONFIG_PRECEDENCE` | `user` (default): preserve existing aliases and functions; `hetfs`: HETFS definitions replace existing ones |
| `HETFS_EDITOR_OVERRIDE` | Set the editor |
| `HETFS_BASH_DISABLE_EZA`, `_FZF`, `_ZOXIDE`, `_STARSHIP` | Disable an individual tool integration |
| `HETFS_BASH_DISABLE_PROMPT` | Disable the native fallback prompt |
| `HETFS_BASH_PRESERVE_PROMPT` | Keep whatever prompt is already defined |

## Features

| Area | Included |
|---|---|
| Environment | XDG defaults, user-local and Homebrew paths, platform detection |
| History | 100,000 entries in memory, 200,000 on disk; existing user values are preserved |
| Aliases | File listing (`eza` with fallback), Git, Docker, SSH |
| Integrations | fzf, zoxide, Starship — each optional; native fallback prompt when Starship is absent |

⚠ **Docker removal aliases** — before use, review the aliases in `bash/modules/`. Deletion aliases are not reversible.

## Uninstall

1. Remove the HETFS `source` line from `~/.bashrc` (or `~/.bash_profile` on macOS Terminal).
2. Optionally delete `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`.
3. On macOS, run `chsh -s /bin/zsh` and remove the setup-script changes as described in [macOS](#macos).

HETFS itself modifies no system files; the macOS setup script is the only exception.

## Development

### Module rules

Contributors adding or modifying modules must follow these rules:

- One responsibility per `.bash` file in `bash/modules/`
- Check dependencies before using them
- No installation, network access, or directory creation during startup
- Safe to source repeatedly
- Respect the ownership contract — see [Repository Boundaries](../docs/architecture/repository-boundaries.md)

### Validation

`shellcheck` must be installed locally. Run from the repository root:

```bash
set -euo pipefail

for f in bash/.bashrc bash/modules/*.bash scripts/macos/setup-bash.sh; do
  bash -n "$f"
done

shellcheck --shell=bash \
  bash/.bashrc \
  bash/modules/*.bash \
  scripts/macos/setup-bash.sh \
  tests/bash/test-startup.sh

bash tests/bash/test-startup.sh
```

All three steps must pass. `bash -n` checks syntax, `shellcheck` performs static analysis, and `test-startup.sh` exercises runtime startup behavior.

## Known issues

- **Configuration precedence conflict:** `local.bash` overrides HETFS definitions even when `HETFS_CONFIG_PRECEDENCE=hetfs`. This contradicts the ownership policy in the [Configuration Contract](../docs/architecture/configuration-contract.md). Tracked as an open issue.
- **Startup test 10** asserts the current (incorrect) precedence behavior and must be updated when the precedence issue is fixed.
- **macOS setup script** has not been validated on macOS. Review the script before running it.

## References

- [Root README](../README.md)
- [Configuration Contract](../docs/architecture/configuration-contract.md) — **Proposed**
- [Startup Lifecycle](../docs/architecture/startup-lifecycle.md) — **Proposed**
- [Repository Boundaries](../docs/architecture/repository-boundaries.md)
- [Feature Parity](../docs/PARITY.md)
