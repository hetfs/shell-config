# Bash and Zsh Feature Parity

Records where Bash and Zsh should behave alike, where they differ, and what remains to be implemented or verified.

Parity means predictable behavior, not identical code. Status describes source implementation, not test results.

- **Implemented:** present in source.
- **Intentional:** an accepted difference between shells.
- **Pending:** implementation or verification remains outstanding.

## Features

| Area | Bash | Zsh | Status |
|---|---|---|---|
| Startup modules | Required and optional | Required and optional | Implemented |
| Non-interactive startup | `.bashrc` returns early | `.zshenv` still applies | Intentional |
| Disable control | `HETFS_BASH_DISABLE`, `BASHRC_DISABLE` | `HETFS_ZSH_DISABLE` | Implemented |
| Repeat guard | None | `_HETFS_ZSHRC_INITIALIZED` | Intentional |
| Definition precedence | `HETFS_CONFIG_PRECEDENCE`: `user` or `hetfs` | Existing user functions are preserved; equivalent setting not implemented | Pending |
| Local configuration | `local.bash`, loaded last | `local.zsh`, loaded last | Implemented |
| XDG and user `PATH` | Absolute XDG paths; personal `PATH` integration | Absolute XDG paths; personal `PATH` integration | Implemented |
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

Ownership and precedence rules are defined in the [Configuration Contract](./architecture/configuration-contract.md).

## Validation

Tests exist in `tests/bash/` and `tests/zsh/`. Source implementation and test coverage must be evaluated separately.

Current automated startup coverage includes:

- Bash definition precedence, startup isolation, disable behavior, and local configuration handling.
- Bash XDG defaults, absolute-path preservation, relative-path fallback, and missing-`HOME` behavior.
- Zsh startup isolation, module loading, optional and required module failures, and repeat initialization.
- Zsh local configuration loading, override behavior, load order, and failure diagnostics.
- Zsh XDG defaults, explicit-value preservation, and `PATH` behavior.

The current test suites report 17 passing Bash startup tests and 17 passing Zsh startup tests.

Before either shell is considered stable, verify:

- Equivalent definition-precedence behavior across both shells.
- Required and optional module failures.
- Deployment ownership and preservation of user-owned files.
- Editor, history, completion, and prompt behavior.
- Integrations and Zsh plugins, including missing dependencies.
- Relative XDG path regression coverage in Zsh.
- Every claimed platform.

## Remaining ownership work

- Verify that `setup-zsh.sh` never overwrites or regenerates user-owned local configuration.
- Complete equivalent definition-precedence behavior in Zsh and add regression tests.
- Verify deployment conflict handling and recovery behavior.

## Other remaining work

- Add Zsh regression tests for relative XDG values across all four XDG Base Directory variables.
- Review general-function modules and complete the remaining editor, completion, integration, and platform validation.

## Related documents

- [Bash](../bash/README.md)
- [Zsh](../zsh/README.md)
- [Configuration Contract](./architecture/configuration-contract.md)
- [Shell and Platform Support](./architecture/shell-and-platform.md)
