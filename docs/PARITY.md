# Bash and Zsh Feature Parity

Records where Bash and Zsh should behave alike, where they differ, and what remains open.

Parity means predictable behavior, not identical code. Status describes source, not test results.

- **Implemented:** present in source.
- **Intentional:** an accepted difference.
- **Pending:** needs verification.
- **Open:** needs a decision.

## Features

| Area | Bash | Zsh | Status |
|---|---|---|---|
| Startup modules | Required and optional | Required and optional | Implemented |
| Non-interactive startup | `.bashrc` returns early | `.zshenv` still applies | Intentional |
| Disable control | `HETFS_BASH_DISABLE`, `BASHRC_DISABLE` | `HETFS_ZSH_DISABLE` | Implemented |
| Repeat guard | None | `_HETFS_ZSHRC_INITIALIZED` | Intentional |
| Local overrides | `local.bash` | None confirmed | Open |
| XDG and user `PATH` | Modules | `.zshenv` | Implemented |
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

## Open decision

`local.bash` loads last, so it can override HETFS definitions even when `HETFS_CONFIG_PRECEDENCE=hetfs`. Decide which takes precedence, then add a regression test.

## Validation

Tests exist in `tests/bash/` and `tests/zsh/`. No passing result is recorded here.

Before either shell is stable, verify:

- Required and optional module failures
- Ownership and repeated sourcing
- Editor, history, completion and prompt behavior
- Integrations and Zsh plugins, including missing dependencies
- Each claimed platform

## Related documents

- [Bash](../bash/README.md)
- [Zsh](../zsh/README.md)
- [Configuration contract](./architecture/configuration-contract.md)
- [Shell and platform support](./architecture/shell-and-platform.md)
