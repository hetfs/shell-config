# Startup Lifecycle

Defines where each supported shell starts and the order in which it loads configuration.

**Status:** Proposed

General startup behavior, configuration ownership, and failure handling are defined in the [Configuration Contract](./configuration-contract.md).

## Bash (4.4+, in progress)

Entry point: `bash/.bashrc`.

The entry point returns early when the shell is non-interactive or when `HETFS_BASH_DISABLE` or `BASHRC_DISABLE` is set.

Startup sequence:

1. Validate the Bash version and resolve the module directory.
2. Initialize configuration ownership.
3. Load required core modules:
   - Environment.
   - Editor.
   - Platform.
   - `PATH`.
   - Shell options.
   - History.
   - Completion.
4. Load required aliases and functions.
5. Load optional application aliases and integrations, including fzf, Zoxide, and Starship.
6. Initialize the native prompt when required.
7. Load the user-owned local configuration:
   `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`.

Login shells read `.bashrc` only when their login configuration sources it.

Alias expansion is disabled while HETFS modules load and restored afterward.

## Zsh (in progress)

Zsh uses separate environment and interactive startup entry points:

- `zsh/.zshenv` runs for every Zsh invocation and must remain minimal.
- `zsh/.zshrc` handles interactive configuration.

The interactive entry point returns early when the shell is non-interactive, when `HETFS_ZSH_DISABLE` is set, or when a successful initialization has already occurred.

Startup sequence:

1. Validate the interactive startup conditions and initialization state.
2. Load required core modules:
   - Editor.
   - Shell options.
   - History.
   - Completion.
3. Load optional application modules and aliases.
4. Load optional integrations:
   - Starship.
   - Zoxide.
   - Plugins.
   - fzf.
5. Load the required fallback prompt.
6. Load the user-owned local configuration from:
   `${ZDOTDIR:-$HOME/.config/zsh}/local.zsh`.
7. Set `_HETFS_ZSHRC_INITIALIZED` after required initialization succeeds.

Missing or unreadable required modules stop initialization. Failures in optional modules are reported without stopping the remaining startup sequence.

The local configuration is loaded after the HETFS-managed modules and fallback prompt. Its presence does not establish that the shared `HETFS_CONFIG_PRECEDENCE` ownership policy is implemented. That behavior remains an outstanding parity requirement.

## Planned shells

| Shell | Intended entry points |
|---|---|
| Fish | `config.fish`, `conf.d/`, `functions/` |
| PowerShell 7+ | Integration only. Profiles belong to [PowerShell Profile](https://github.com/hetfs/powershell-profile). |
| Nushell | `env.nu`, `config.nu`, autoload directories, `login.nu` |

PowerShell integration must respect `-NoProfile` and `-NonInteractive`. It must never change the execution policy.

## Validation

Startup lifecycle tests must cover:

- Correct startup entry points and module load order.
- Interactive and non-interactive behavior.
- Disable controls.
- Required module failures.
- Optional module failures and failure isolation.
- Repeated sourcing and initialization guards.
- User-owned local configuration loading.
- Login, interactive, non-interactive, and remote contexts.
- Configuration ownership and precedence behavior.

## Unresolved

- Implement and validate the shared `HETFS_CONFIG_PRECEDENCE` behavior for Zsh.
- Establish the final startup entry points and directory layouts for planned shells.
- Determine whether fzf should load after Zsh plugins.
- Complete and verify startup lifecycle parity across supported shells.
