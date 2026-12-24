# HETFS Shell Config

Native, modular shell configuration across platforms.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Status](https://img.shields.io/badge/status-active%20development-blue.svg)](#development-status)
[![Shells](https://img.shields.io/badge/shells-5-informational.svg)](#shell-support)

## Overview

HETFS Shell Config provides maintainable, modular configurations for command-line shells. Each implementation uses its shell's native language, configuration mechanisms, and startup conventions while following consistent standards for organization, ownership, and validation.

The project covers five shells:

- **Bash**
- **Zsh**
- **Fish**
- **PowerShell 7+**
- **Nushell**

**Development status:** Active development. Bash and Zsh are in progress. The remaining shell implementations are planned. No release has been published.

## Shell Support

| Shell      | Minimum version  | Status      |
|------------|------------------|-------------|
| Bash       | 4.4+             | In progress |
| Zsh        | To be established| In progress |
| Fish       | To be established| Planned     |
| PowerShell | 7.0+             | Planned     |
| Nushell    | To be established| Planned     |

Linux, macOS, and Windows are target platforms, not compatibility guarantees. Support must be validated for each relevant shell and execution environment.

Relevant environments include:

- Native Linux and macOS
- Native Windows
- Windows Subsystem for Linux (WSL)
- MSYS2
- Git Bash

> **Note:** macOS ships with Bash 3.2 by default. Install Bash 4.4 or newer to use the supported Bash configuration.

## Getting Started

The shell-specific guides cover prerequisites, installation, configuration, integrations, and validation.

- [Bash Configuration](./bash/)
- [Zsh Configuration](./zsh/)

Fish, PowerShell 7+, and Nushell guides will be added as their implementations progress.

## Design Principles

- **Native:** Use each shell's language, capabilities, and startup conventions.
- **Modular:** Keep configuration components focused on clear responsibilities.
- **Portable:** Handle platform and runtime differences explicitly.
- **Optional integrations:** Do not require external applications for core configuration.
- **Safe startup:** Keep provisioning and deployment separate from shell initialization.
- **Explicit ownership:** Preserve user-owned configuration by default.
- **Independent implementations:** Avoid shared runtime abstractions and cross-shell synchronization.
- **Validated compatibility:** Document support only when backed by relevant validation evidence.

## Configuration Ownership

HETFS Shell Config manages shell-side configuration. External applications retain ownership of their installation, updates, native configuration, themes, and plugins.

PowerShell profile lifecycle and profile configuration management belong to the separate [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) project.

User-level dotfiles and chezmoi management belong to [HETFS Archdotfiles](https://github.com/hetfs/archdotfiles).

## Documentation

### Architecture

- [Architecture Overview](./docs/architecture/overview.md)
- [System Architecture](./docs/architecture/architecture.md)
- [Configuration Contract](./docs/architecture/configuration-contract.md)
- [Repository Boundaries](./docs/architecture/repository-boundaries.md)
- [Module Design](./docs/architecture/module-design.md)
- [Startup Lifecycle](./docs/architecture/startup-lifecycle.md)
- [Environment Management](./docs/architecture/environment-management.md)
- [External Tool Integration](./docs/architecture/external-tool-integration.md)

### Development

- [Feature Parity](./docs/PARITY.md)
- [Contributing Guide](./CONTRIBUTING.md)
- [Changelog](./CHANGELOG.md)

## Contributing and Security

Before submitting changes, review the [Contributing Guide](./CONTRIBUTING.md).

To report a vulnerability privately, follow the [Security Policy](./SECURITY.md).

## Related Projects

| Project                                                                 | Responsibility                                                      |
|-------------------------------------------------------------------------|---------------------------------------------------------------------|
| [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) | PowerShell 7+ profile lifecycle and configuration management        |
| [HETFS Neovim Config](https://github.com/hetfs/nvim-config)             | Neovim configuration                                                |
| [HETFS WezTerm Config](https://github.com/hetfs/wezterm-config)         | WezTerm configuration                                               |
| [HETFS Arch-Hyprland](https://github.com/hetfs/Arch-hyprland)           | Arch Linux installation and Hyprland system setup                   |
| [HETFS Archdotfiles](https://github.com/hetfs/archdotfiles)             | User-level dotfiles and chezmoi management                          |

These projects maintain separate ownership boundaries. Shell Config integrates with them only where explicitly required.

## License

Released under the [MIT License](./LICENSE).

---

<div align="center">Familiar workflows. Native shells. Across platforms.

## HETFS LTD. Code for a Brighter Future.</div>
