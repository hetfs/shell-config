# Startup Lifecycle

Defines where each shell starts and the order it loads configuration.

**Status:** Proposed

General startup and failure rules are in the [Configuration Contract](./configuration-contract.md).

## Bash (4.4+, in progress)

Entry point: `bash/.bashrc`. It returns early if non-interactive or if `HETFS_BASH_DISABLE` or `BASHRC_DISABLE` is set.

1. Version check and module directory.
2. Ownership.
3. Required: environment, editor, platform, `PATH`, options, history, completion.
4. Required: aliases and functions.
5. Optional: application aliases, fzf, Zoxide, Starship.
6. Required: native prompt.
7. Optional: `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`.

Login shells read `.bashrc` only if their login file sources it. Alias expansion is disabled while modules load, then restored.

## Zsh (in progress)

`zsh/.zshenv` runs for every invocation and stays minimal. `zsh/.zshrc` returns early if non-interactive, disabled (`HETFS_ZSH_DISABLE`) or already initialized.

1. Required: editor, options, history, completion.
2. Optional: application modules and aliases.
3. Optional: Starship, Zoxide, plugins, fzf.
4. Required: fallback prompt.
5. Set `_HETFS_ZSHRC_INITIALIZED` on success.

There is no local override stage.

## Planned shells

| Shell | Intended entry points |
|---|---|
| Fish | `config.fish`, `conf.d/`, `functions/` |
| PowerShell 7+ | Integration only; profiles belong to [PowerShell Profile](https://github.com/hetfs/powershell-profile) |
| Nushell | `env.nu`, `config.nu`, autoload directories, `login.nu` |

PowerShell integration must respect `-NoProfile` and `-NonInteractive` and never change execution policy.

## Validation

Test load order, disable controls, module failures, repeated sourcing, and login, interactive, non-interactive and remote contexts.

## Unresolved

- Whether Zsh needs a local override file.
- Entry points and layout for planned shells.
- Whether fzf should load after Zsh plugins.
