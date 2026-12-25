# HETFS Shell Config: Bash

Install, configure and validate the HETFS interactive Bash environment.

## Requirements

- Bash 4.4+ on Linux, macOS, WSL or MSYS
- A home directory

External tools are optional. Missing ones are skipped.

## Install

Keep the repository in a stable location. Back up `~/.bashrc`, then add this line with your actual path:

```bash
source "$HOME/path/to/shell-config/bash/.bashrc"
```

Source the repository file directly. Don't copy or symlink it, because modules resolve relative to its path.

### macOS

The system Bash (3.2) is too old. With [Homebrew](https://brew.sh) installed, run as your normal user, without `sudo`:

```bash
bash scripts/macos/setup-bash.sh
```

**This changes your system.** It installs or upgrades Bash, may use `sudo` to edit `/etc/shells`, updates your login profile (with a backup) and changes your login shell.

To switch back, run `chsh -s /bin/zsh`. Remove the `/etc/shells` entry and the `HETFS macOS Bash` profile block separately.

## Customization

Put your settings in `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`. It loads after HETFS modules and can override them.

## Controls

Set these before sourcing `.bashrc`. Any non-empty value enables a disable or preserve control.

| Variable | Effect |
|---|---|
| `HETFS_BASH_DISABLE` or `BASHRC_DISABLE` | Skip HETFS setup |
| `HETFS_CONFIG_PRECEDENCE` | `user` (default) keeps existing aliases and functions; `hetfs` replaces them |
| `HETFS_EDITOR_OVERRIDE` | Choose the editor |
| `HETFS_BASH_DISABLE_{EZA,FZF,ZOXIDE,STARSHIP}` | Disable an integration |
| `HETFS_BASH_DISABLE_PROMPT` | Disable the native fallback prompt |
| `HETFS_BASH_PRESERVE_PROMPT` | Keep an existing prompt |

## Features

- **Environment:** XDG defaults, user and Homebrew paths, platform detection.
- **History:** 100,000 entries in memory, 200,000 on disk; existing values are preserved.
- **Aliases:** listing (eza with fallbacks), Git, Docker and SSH.
- **Integrations:** fzf, zoxide, and Starship with a native fallback prompt.

Review Docker removal aliases before using them.

## Module Rules

- One responsibility per `.bash` file in `bash/modules/`.
- Check dependencies before use.
- No installation, network access or directory creation at startup.
- Safe to source repeatedly and respects configuration ownership.

## Validation

Run from the repository root.

```bash
(
  failed=0
  for f in bash/.bashrc bash/modules/*.bash scripts/macos/setup-bash.sh; do
    bash -n "$f" || { echo "FAIL: $f" >&2; failed=1; }
  done
  shellcheck --shell=bash bash/.bashrc bash/modules/*.bash \
    scripts/macos/setup-bash.sh tests/bash/test-startup.sh || failed=1
  bash tests/bash/test-startup.sh || failed=1
  exit "$failed"
)
```

## References

- [Configuration Contract](../docs/architecture/configuration-contract.md) (Proposed)
- [Startup Lifecycle](../docs/architecture/startup-lifecycle.md) (Proposed)
- [Repository Boundaries](../docs/architecture/repository-boundaries.md)

## Unresolved

- `local.bash` overrides HETFS even under `hetfs` precedence, which conflicts with the ownership policy.
- Startup test 10 expects that override and needs revisiting with the fix.
- The macOS setup script needs testing on macOS.
