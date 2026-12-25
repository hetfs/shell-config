# HETFS Shell Config

**Native shell configuration. Modular architecture. Consistent workflows across shells.**

HETFS Shell Config is being developed to provide a consistent, modular configuration experience across Bash, Zsh, Fish, PowerShell 7+, and Nushell.

Users often maintain separate configurations for different shells and platforms. This project aims to establish shared conventions without hiding or replacing each shell's native behavior.

## Project Status

**Active development.** No release has been published, and no platform is validated yet.

| Shell | Minimum version | Development status |
|---|---:|---|
| Bash | 4.4+ | In progress |
| Zsh | TBD | In progress |
| Fish | TBD | Planned |
| PowerShell | 7.0+ | Planned |
| Nushell | TBD | Planned |

Status definitions:

- **In progress:** An implementation exists and is under active development. This does not mean it is production-ready or fully validated.
- **Planned:** Design and requirements may exist, but implementation has not started.
- **TBD:** The minimum version has not yet been established.

The project targets Linux, macOS, and Windows environments where the relevant shell is available. These are target environments, not claims of validated platform support.

See [Shell and Platform Support](./docs/architecture/shell-and-platform.md) for the target compatibility matrix.

## Shell Implementations

The project is being developed as independent native configurations for each shell.

### Bash — In progress

Modular interactive Bash configuration targeting Bash 4.4 and newer.

Current implementation areas include:

- Environment and platform detection
- Shell options and history configuration
- Editor selection and aliases
- Utility functions
- Prompt configuration
- Optional integrations for tools such as Git, Docker, SSH, eza, fzf, Zoxide, and Starship

Implementation coverage and verification status are tracked in the [Feature Parity](./docs/PARITY.md) document. The presence of an integration does not imply that it has been validated across all target environments.

See the [Bash README](./bash/README.md) for its current setup and usage instructions.

### Zsh — In progress

Native Zsh environment and interactive configuration.

Current implementation areas include:

- Environment and XDG directory configuration
- Shell options, history, and completion
- Aliases and utility functions
- Optional plugin and tool integrations
- Prompt configuration

Implementation coverage and verification status are tracked in the [Feature Parity](./docs/PARITY.md) document.

See the [Zsh README](./zsh/README.md) for its current setup and usage instructions.

### Fish — Planned

A native Fish configuration following the project's shared architectural principles.

### PowerShell — Planned

PowerShell 7+ support is planned. Its implementation remains in the separate `pwsh-config` project.

### Nushell — Planned

A native Nushell configuration following the project's shared architectural principles.

## Design Principles

- **Native configuration:** Use each shell's native configuration model and conventions.
- **Modular architecture:** Separate responsibilities into maintainable components.
- **Explicit ownership:** Define which configuration the project manages and preserve user-owned configuration according to the ownership contract.
- **Optional integrations:** Detect external tools before using them. Missing optional tools must not break unrelated configuration.
- **Safe initialization:** Normal shell startup must not install software, download files, access the network, or perform provisioning.
- **Cross-platform design:** Account for platform differences without assuming identical behavior across operating systems.
- **Validation:** Test configuration behavior and platform compatibility rather than treating implementation presence as proof of correctness.

## Project Scope

HETFS Shell Config owns shell-level configuration and initialization behavior, including:

- Environment variables and session configuration
- PATH management
- Shell options and history
- Aliases and functions
- Completion and keybindings
- Prompt initialization
- Optional command-line tool integrations
- Shell diagnostics and validation

### What This Project Does Not Own

The project does not manage:

- Operating system installation or configuration
- Package manager installation, updates, or package lifecycle
- Application installation or upgrades
- Editor or terminal emulator configuration
- General-purpose dotfile synchronization
- External applications' configuration files or application data

These boundaries keep shell configuration independent from system provisioning and application-specific configuration.

See [Repository Boundaries](./docs/architecture/repository-boundaries.md) for ownership details.

## Getting Started

Deployment is per-shell. Each shell's README documents its own configuration layout, setup, and activation process.

There is intentionally no universal installer. The supported deployment models and activation requirements differ between shells and platforms.

Current implementation documentation:

- [Bash setup and usage](./bash/README.md)
- [Zsh setup and usage](./zsh/README.md)

Fish, PowerShell, and Nushell implementation guides will be added as their implementations progress.

## Development and Validation

Before contributing, read [CONTRIBUTING.md](./CONTRIBUTING.md). It documents the development workflow, repository conventions, and validation expectations.

The architecture documents define the intended design and requirements. Documents marked **Proposed** describe intended behavior, not necessarily implemented or verified behavior.

Useful starting points:

1. [Architecture Overview](./docs/architecture/overview.md)
2. [Configuration Contract](./docs/architecture/configuration-contract.md)
3. [Module Design](./docs/architecture/module-design.md)
4. [Startup Lifecycle](./docs/architecture/startup-lifecycle.md)
5. [Feature Parity](./docs/PARITY.md)

Use the parity tracker to distinguish implemented features from missing functionality and outstanding validation.

## Documentation

| Document | Description |
|---|---|
| [Architecture Overview](./docs/architecture/overview.md) | Architecture index and design overview |
| [Feature Parity](./docs/PARITY.md) | Implementation coverage and outstanding verification |
| [Repository Boundaries](./docs/architecture/repository-boundaries.md) | Project ownership and related repositories |
| [Contributing](./CONTRIBUTING.md) | Development workflow and contribution requirements |
| [Changelog](./CHANGELOG.md) | Project changes |
| [Security Policy](./SECURITY.md) | Vulnerability reporting |

The architecture overview links to the detailed architecture documents, including the configuration contract, module design, startup lifecycle, environment management, external tool integration, and shell/platform requirements.

## Related Projects

These projects are maintained independently. They are listed for ecosystem discovery and do not expand the scope or ownership of HETFS Shell Config.

- [pwsh-config](https://github.com/hetfs/pwsh-config) — PowerShell profile configuration
- [nvim-config](https://github.com/hetfs/nvim-config) — Neovim configuration
- [wezterm-config](https://github.com/hetfs/wezterm-config) — WezTerm configuration
- [Arch-Hyprland](https://github.com/hetfs/Arch-hyprland) — Arch Linux and Hyprland system setup
- [Archdotfiles](https://github.com/hetfs/archdotfiles) — User-level dotfiles and chezmoi management

## Getting Help

For questions, bug reports, or implementation discussions, use the [GitHub Issues](https://github.com/hetfs/shell-config/issues) page.

For security vulnerabilities, follow the private reporting instructions in the [Security Policy](./SECURITY.md).

## License

This project is licensed under the [MIT License](./LICENSE).

---

**HETFS LTD. Code for a Brighter Future**
