
# Bash and Zsh Feature Parity

Records where Bash and Zsh should behave alike, where they differ, and what remains to be verified.

Parity means predictable behavior, not identical code. Status describes source implementation, not test results.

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
| Precedence setting | `user` default, `hetfs` optional | Same | Pending |
| Local overrides | `local.bash` | `local.zsh` pending | Pending |
| XDG and user `PATH` | Modules; relative XDG values accepted | `.zshenv`; relative XDG values rejected | Pending |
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

Ownership and precedence: [Configuration Contract](./architecture/configuration-contract.md).

## Validation

Tests exist in `tests/bash/` and `tests/zsh/`. Source implementation and test coverage must be evaluated separately.

Before either shell is considered stable, verify:

- Required and optional module failures.
- Ownership precedence and repeated sourcing.
- Local configuration loading and override behavior.
- Editor, history, completion, and prompt behavior.
- Integrations and Zsh plugins, including missing dependencies.
- Every claimed platform.

## Remaining ownership work

- Add `${ZDOTDIR:-$HOME/.config/zsh}/local.zsh`, loaded after the fallback prompt.
- Test both precedence values, local overrides, and missing or failing local files in both shells.
- Check that `setup-zsh.sh` never overwrites local files.
- Verify that Bash local configuration remains the final loading stage.
- Align the `.zshrc` module-directory fallback with `${ZDOTDIR:-$HOME/.config/zsh}`.

## Other remaining work

- Reject relative XDG values in Bash and add a regression test.

## Related documents

- [Bash](../bash/README.md)
- [Zsh](../zsh/README.md)
- [Configuration Contract](./architecture/configuration-contract.md)
- [Shell and Platform Support](./architecture/shell-and-platform.md)
