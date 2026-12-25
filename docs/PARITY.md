# Bash and Zsh Feature Parity

Records where Bash and Zsh should behave alike, where they differ, and what remains open.

Parity means predictable behavior, not identical code. Status describes source, not test results.

- **Implemented:** present in source.
- **Intentional:** an accepted difference.
- **Pending:** needs implementation or verification.

## Features

| Area | Bash | Zsh | Status |
|---|---|---|---|
| Startup modules | Required and optional | Required and optional | Implemented |
| Non-interactive startup | `.bashrc` returns early | `.zshenv` still applies | Intentional |
| Disable control | `HETFS_BASH_DISABLE`, `BASHRC_DISABLE` | `HETFS_ZSH_DISABLE` | Implemented |
| Repeat guard | None | `_HETFS_ZSHRC_INITIALIZED` | Intentional |
| Definition precedence | `user` default, `hetfs` optional | Preserves user functions; no setting | Pending |
| Local configuration | `local.bash`, loaded last | `local.zsh`, loaded last | Implemented |
| XDG and user `PATH` | Absolute XDG paths, user `PATH` | Absolute XDG paths, user `PATH` | Implemented |
| Platform and Homebrew detection | Present | Not required | Intentional |
| Editor selection | Native module | Native module | Pending |
| Automatic `cd` | `autocd` | `AUTO_CD` | Pending |
| Other shell options | `cdspell`, `dirspell`, `globstar` | `NO_BEEP`, `NUMERIC_GLOB_SORT` | Intentional |
| History | Append, filter duplicates | Also shared, XDG location, opt-outs | Intentional |
| Completion | Native | `compinit` | Pending |
| Aliases (general, Eza, Git, Docker, SSH) | Modules | Modules | Implemented |
| General functions | Module, contents unreviewed | None confirmed | Pending |
| fzf, Zoxide, Starship | Optional modules | Optional modules | Pending |
| Fallback prompt | Native | Native | Implemented |
| Plugins | None | Optional, see Zsh docs | Intentional |

Ownership and precedence rules: [Configuration Contract](./architecture/configuration-contract.md).

## Validation

Startup tests in `tests/bash/` and `tests/zsh/` cover isolation, local configuration and XDG handling. Passing them does not establish parity or platform support.

Before either shell is stable, verify:

- Required and optional module failures.
- Editor, history, completion and prompt behavior.
- Integrations and Zsh plugins, including missing dependencies.
- Each claimed platform.

## Remaining work

- Implement `HETFS_CONFIG_PRECEDENCE` in Zsh and add regression tests.
- Verify that deployment, including `setup-zsh.sh`, preserves user files and handles conflicts and recovery.
- Review general functions.
- Define the required shell and platform validation matrix.

## Related documents

- [Bash](../bash/README.md)
- [Zsh](../zsh/README.md)
- [Shell and Platform Support](./architecture/shell-and-platform.md)
