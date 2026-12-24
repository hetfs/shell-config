# Repository Boundaries

Defines what HETFS Shell Config owns and what belongs elsewhere.

**Status:** Proposed

## Shell Config owns

- Native startup and interactive behavior for Bash, Zsh, Fish and Nushell.
- Explicitly approved shell-side integration for PowerShell 7+.
- Session environment and `PATH`, aliases, functions, completion, key bindings and prompt initialization.
- Shell-side tool integration, diagnostics, tests and documentation.

## Owned elsewhere

| Responsibility | Owner |
|---|---|
| Personal settings, overrides and unmanaged startup files | User |
| Application settings, plugins, themes, data and lifecycle | Application |
| OS, packages and system-wide configuration | Platform |
| PowerShell profile lifecycle and deployment | [PowerShell Profile](https://github.com/hetfs/powershell-profile) |
| Dotfiles and chezmoi | [Archdotfiles](https://github.com/hetfs/archdotfiles) |
| Neovim configuration | [Neovim Config](https://github.com/hetfs/nvim-config) |
| WezTerm configuration | [WezTerm Config](https://github.com/hetfs/wezterm-config) |
| Arch installation and Hyprland setup | [Arch-Hyprland](https://github.com/hetfs/Arch-hyprland) |

## Rules

- Using or loading an asset does not transfer ownership.
- Core startup must not depend on a related project.
- Cross-project integration needs a documented interface, owner, failure behavior and tests.
- Shared tooling must not create runtime dependencies between shells.
- If ownership is unclear, leave the asset unchanged.

## Changing a boundary

Requires architecture review covering the owner, reason, compatibility impact and tests. Changes to existing user configuration also need conflict handling and migration guidance.

## Unresolved

- Which PowerShell integration is approved.
- Whether `setup-zsh.sh` falls within scope, given that dotfile deployment does not.

## Related documents

- [Configuration Contract](./configuration-contract.md)
- [External Tool Integration](./external-tool-integration.md)
- [Feature Parity](../PARITY.md)
