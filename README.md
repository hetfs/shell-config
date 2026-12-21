<div align="center">

# HETFS Shell Config

**Cross-platform, modular, shell-native configurations for Bash, Zsh, Fish, PowerShell 7+, and Nushell.**

[![Status](https://img.shields.io/badge/status-initial%20development-yellow)]()
[![Shells](https://img.shields.io/badge/shells-5-blue)]()
[![Organization](https://img.shields.io/badge/organization-HETFS%20LTD.-black)]()

</div>

---

## Overview

HETFS Shell Config provides a consistent, maintainable, and portable approach to configuring the five supported shells across operating systems and development environments.

The project focuses exclusively on **shell configuration**, **shell behavior**, and **shell-native integrations**. Each shell retains its own syntax, startup lifecycle, conventions, and capabilities.

The project follows a documentation-first development process. Architecture, configuration contracts, platform support, and validation requirements are established before implementation begins.

## At a Glance

| Field | Value |
| --- | --- |
| Status | Initial development |
| Repository | `hetfs/shell-config` |
| Organization | HETFS LTD. |
| Document | README |
| Version | 1.0 |
| Last Updated | 2026-12-21 |

## Supported Shells

The official project scope includes exactly five shells. No additional shell is included without an explicit architectural decision.

| Shell | Scope |
| --- | --- |
| [Bash](https://www.gnu.org/software/bash/) | Native Bash configuration and shell functionality |
| [Zsh](https://www.zsh.org/) | Native Zsh configuration and shell functionality |
| [Fish](https://fishshell.com/) | Native Fish configuration and shell functionality |
| [PowerShell](https://github.com/PowerShell/PowerShell) | PowerShell 7+ configuration and shell functionality |
| [Nushell](https://www.nushell.sh/) | Native Nushell configuration and shell functionality |

Platform support is documented and validated independently for each shell. Availability and behavior may differ across Linux, macOS, and Windows.

## Goals

- **Cross-platform compatibility** — Support declared operating systems and environments without assuming identical behavior.
- **Modular architecture** — Organize configurations into maintainable, independently understandable components.
- **Native-first design** — Preserve each shell's syntax, startup model, and native capabilities.
- **Explicit capability detection** — Check required commands and features before using them.
- **Minimal dependencies** — Avoid unnecessary external tools and runtime requirements.
- **Safe configuration** — Preserve predictable shell behavior and avoid destructive operations.
- **Reproducibility** — Make configuration behavior consistent and repeatable.
- **Automated validation** — Test syntax, behavior, compatibility, and regression conditions.
- **Clear scope** — Keep project responsibilities focused on the five supported shells.

## Design Principles

### Shell-native configuration

Each shell has its own syntax, startup behavior, conventions, and configuration capabilities. Shell Config respects these differences. Shared design principles may guide all five implementations, but shell-specific code remains native to its target shell.

### Modular organization

Configuration is organized around clear responsibilities rather than large, tightly coupled startup scripts. Modules should be independently maintainable, have explicit prerequisites, and load only in appropriate execution contexts.

### Platform awareness

Configuration behavior accounts for operating system differences, executable availability, filesystem conventions, and environment variables. Platform-specific behavior must be explicit rather than assumed.

### Safe startup

Shell startup must remain predictable. Configuration loading must not silently install software, download dependencies, perform destructive operations, or modify unrelated user configuration.

### Validation before implementation

Configuration changes must be validated against documented requirements. Automated checks should cover syntax, supported shell versions, startup behavior, and relevant platform compatibility.

## Scope

### In scope

HETFS Shell Config is responsible for:

- Native configuration for Bash, Zsh, Fish, PowerShell 7+, and Nushell.
- Shell startup and initialization behavior.
- Shell-specific environment and `PATH` management.
- Functions, aliases, abbreviations, and command behavior.
- Shell options, key bindings, and completion integration.
- Optional external-tool initialization at the shell boundary.
- Platform and capability detection required by shell configuration.
- Configuration validation, diagnostics, and regression tests.

### Out of scope

The project does **not** manage:

- General operating-system configuration.
- Package management.
- Application configuration.
- Editor configuration.
- Terminal emulator configuration.

External tools may be detected and integrated when available. Their installation, updates, and native configuration are outside the project's scope.

## Development Approach

Development follows a documentation-first, milestone-based process.

1. Establish project conventions and contribution requirements.
2. Define architecture and configuration contracts.
3. Document supported shells, versions, and platforms.
4. Define startup, environment, and module behavior.
5. Establish automated validation and regression testing.
6. Implement shell configurations incrementally.
7. Validate implementation against documented requirements.

Each milestone must have explicit acceptance criteria and validation requirements before the next milestone begins.

## Contributing

Contributions must follow the project's architecture, configuration contracts, and coding standards.

Before introducing a module or external integration, contributors should establish:

- Its responsibility and expected behavior.
- The shells and platforms it supports.
- Its runtime and executable requirements.
- Its startup and failure behavior.
- Its security and performance implications.
- Its validation and regression tests.

## Architecture Documentation

The project's architecture is documented across the following documents:

| Document | Description |
| --- | --- |
| [Architecture Overview](./docs/architecture/overview.md) | High-level architectural overview |
| [Architecture](./docs/architecture/architecture.md) | System architecture and component model |
| [Shell and Platform Support](./docs/architecture/shell-and-platform-support.md) | Shell compatibility and platform matrix |
| [Configuration Contract](./docs/architecture/configuration-contract.md) | Configuration ownership and initialization rules |
| [Repository Boundaries](./docs/architecture/repository-boundaries.md) | Cross-repository ownership and integration |
| [Module Design](./docs/architecture/module-design.md) | Module structure, loading, and contracts |
| [Startup Lifecycle](./docs/architecture/startup-lifecycle.md) | Shell-native startup sequences |
| [External Tool Integration](./docs/architecture/external-tool-integration.md) | Optional external-tool integration model |

## Related Projects

Explore other projects within the HETFS engineering ecosystem:

| Project | Description |
| --- | --- |
| [HETFS pwsh-config](https://github.com/hetfs/pwsh-config) | PowerShell configuration and shell environment management. |
| [HETFS Neovim Config](https://github.com/hetfs/nvim-config) | Native-first Neovim configuration. |
| [HETFS WezTerm Config](https://github.com/hetfs/wezterm-config) | WezTerm terminal emulator configuration. |
| [HETFS Arch-Hyprland](https://github.com/hetfs/Arch-hyprland) | Arch Linux installation and Hyprland desktop environment setup. |
| [HETFS Archdotfiles](https://github.com/hetfs/archdotfiles) | Arch Linux user dotfiles and development environment configurations managed with chezmoi. |

These projects are independently maintained. Their inclusion here provides ecosystem discoverability and does not change the scope or responsibilities of HETFS Shell Config.

## License

The project license will be documented when the licensing decision is finalized.

---

<div align="center">

**Same workflow. Same muscle memory. Any OS.**

HETFS LTD. — Code for a Brighter Future

</div>
