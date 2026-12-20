<div align="center">

# HETFS Shell Config

Cross-platform, modular shell configurations for Bash, Zsh, Fish, PowerShell, and Nushell.

</div>

---

HETFS Shell Config provides a consistent, maintainable, and portable approach to managing shell configurations across supported operating systems and development environments.

The project focuses on shell behavior, configuration, and usability while preserving each shell's native conventions and capabilities.

## Project Status

| Field | Value |
| --- | --- |
| **Status** | Initial development |
| **Repository** | [hetfs/shell-config](https://github.com/hetfs/shell-config) |
| **Organization** | HETFS LTD. |

The repository is currently being established. Architecture, configuration contracts, platform support, and validation requirements will be defined before implementation begins.

## Supported Shells

The official project scope includes five shells:

| Shell | Scope |
| --- | --- |
| **Bash** | Bash configuration and shell functionality |
| **Zsh** | Zsh configuration and shell functionality |
| **Fish** | Fish configuration and shell functionality |
| **PowerShell** | PowerShell 7+ configuration and shell functionality |
| **Nushell** | Nushell configuration and shell functionality |

Platform support will be documented and validated independently for each shell. Availability and behavior may differ across Linux, macOS, and Windows.

## Project Goals

- **Cross-platform compatibility** — Support multiple operating systems without assuming identical environments.
- **Modular architecture** — Organize configurations into maintainable, independently understandable components.
- **Native-first design** — Preserve shell-specific behavior instead of forcing every shell into a common configuration model.
- **Explicit capability detection** — Detect available commands, features, and platform capabilities before using them.
- **Minimal dependencies** — Avoid unnecessary external dependencies and installation requirements.
- **Safe configuration** — Preserve existing shell behavior and avoid destructive changes.
- **Reproducibility** — Make configuration deployment predictable and repeatable.
- **Automated validation** — Test configuration syntax, behavior, and platform-specific requirements.
- **Clear ownership** — Keep responsibilities separate from other HETFS repositories.

## Architectural Principles

### Shell-native configuration

Each shell has its own syntax, startup behavior, conventions, and configuration capabilities.

Shell Config will respect these differences. Shared functionality may follow common design principles, but shell-specific implementations will remain native to their respective environments.

### Modular organization

Configurations should be organized around clear responsibilities rather than implemented as large, tightly coupled startup scripts.

Modules should be independently maintainable and loaded only when their requirements are satisfied.

### Platform awareness

Configuration behavior must account for operating system differences, executable availability, filesystem conventions, and environment variables.

Platform-specific behavior must be explicit rather than assumed.

### Safe startup

Shell startup must remain predictable.

Configuration loading should not silently install software, download dependencies, perform destructive operations, or modify unrelated user configuration.

### Validation before deployment

Configuration changes should be validated before they are considered ready for deployment.

Automated checks should cover syntax, configuration contracts, supported shell versions, and relevant platform behavior.

## Repository Boundaries

HETFS Shell Config is part of a broader ecosystem of independently maintained engineering projects.

| Repository | Responsibility |
| --- | --- |
| **[shell-config](https://github.com/hetfs/shell-config)** | Cross-platform configurations for the five supported shells |
| **[pwsh-config](https://github.com/hetfs/pwsh-config)** | Dedicated PowerShell 7+ profile configuration and management |
| **[nvim-config](https://github.com/hetfs/nvim-config)** | Neovim configuration |
| **[wezterm-config](https://github.com/hetfs/wezterm-config/blob/main/README.md)** | WezTerm terminal emulator configuration |

These repositories should integrate through explicit interfaces rather than duplicate configuration ownership.

In particular:

- [Shell Config](https://github.com/hetfs/shell-config) owns shell-specific configuration.
- [pwsh-config](https://github.com/hetfs/pwsh-config) owns its dedicated PowerShell profile implementation.
- [Neovim configuration](https://github.com/hetfs/nvim-config) remains independently maintained.
- WezTerm configuration is maintained in [wezterm-config](https://github.com/hetfs/wezterm-config/blob/main/README.md).

Terminal emulators, editors, and unrelated developer tools are outside this repository's ownership unless a future architectural decision explicitly establishes an integration boundary.

## Development Approach

Development follows a documentation-first, milestone-based process.

1. Establish project governance and contribution standards.
2. Define the architecture and repository structure.
3. Document supported shells, versions, and platforms.
4. Define configuration loading and deployment contracts.
5. Establish automated validation and regression testing.
6. Implement shell configurations incrementally.
7. Validate changes against the documented contracts.

Each milestone should have explicit acceptance criteria and validation requirements before the next milestone begins.

## Contributing

Contributions should follow the project's documented architecture, configuration contracts, and coding standards.

Before introducing a new module or dependency, contributors should establish:

- Its responsibility and ownership.
- The shells and platforms it supports.
- Its runtime requirements.
- Its failure behavior.
- Its validation and regression tests.

See [`CONTRIBUTING.md`](./CONTRIBUTING.md) for contribution guidelines as they are established.

## License

The project license will be documented when the repository's licensing decision is finalized.

---

<div align="center">

**HETFS LTD. — Code for a Brighter Future**

</div>
