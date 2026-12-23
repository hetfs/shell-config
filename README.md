# HETFS Shell Config

**Cross-platform, modular, shell-native configuration for Bash, Zsh, Fish, PowerShell 7+, and Nushell.**

![Status](https://img.shields.io/badge/status-initial%20development-yellow)
![Shells](https://img.shields.io/badge/shells-5-blue)
![Organization](https://img.shields.io/badge/organization-HETFS%20LTD.-black)

---

## Overview

HETFS Shell Config provides a consistent, maintainable, and portable way to configure five shells across operating systems and development environments.

The project covers shell configuration, shell behavior, and shell-native integrations only. Each shell retains its own syntax, startup lifecycle, conventions, and capabilities.

Development is documentation-first: architecture, configuration contracts, platform support, and validation requirements are established before implementation begins.

## Goals

- **Cross-platform compatibility** — support declared operating systems and environments without assuming identical behavior.
- **Modular architecture** — organize configuration into maintainable, independently understandable components.
- **Native-first design** — preserve each shell's syntax, startup model, and native capabilities.
- **Explicit capability detection** — verify required commands and features before use.
- **Minimal dependencies** — avoid unnecessary external tools and runtime requirements.
- **Safe, reproducible configuration** — keep behavior predictable, repeatable, and free of destructive operations.
- **Automated validation** — test syntax, behavior, compatibility, and regressions.
- **Clear scope** — stay focused on the five supported shells.

## Design Principles

### Shell-native configuration

Each shell has its own syntax, startup behavior, and conventions. Shell Config respects those differences. Shared design principles guide all five implementations, but shell-specific code stays native to its target shell.

### Modular organization

Configuration is organized around clear responsibilities rather than large, tightly coupled startup scripts. Modules are independently maintainable, declare their prerequisites, and load only in appropriate execution contexts.

### Platform awareness

Configuration accounts for differences in operating systems, executable availability, filesystem conventions, and environment variables. Platform-specific behavior is explicit, never assumed.

### Safe startup

Shell startup must remain predictable. Configuration loading must not silently install software, download dependencies, perform destructive operations, or modify unrelated user configuration.

### Validation before implementation

Changes are validated against documented requirements. Automated checks cover syntax, supported shell versions, startup behavior, and relevant platform compatibility.

## Scope

### In scope

- Native configuration for Bash, Zsh, Fish, PowerShell 7+, and Nushell.
- Shell startup and initialization behavior.
- Shell-specific environment and `PATH` management.
- Functions, aliases, abbreviations, and command behavior.
- Shell options, key bindings, and completion integration.
- Optional external-tool initialization at the shell boundary.
- Platform and capability detection required by shell configuration.
- Configuration validation, diagnostics, and regression tests.

### Out of scope

- General operating-system configuration.
- Package management.
- Application configuration.
- Editor configuration.
- Terminal emulator configuration.

External tools may be detected and integrated when available. Their installation, updates, and native configuration are outside the project's scope.

## Supported Shells

The project supports exactly five shells. Adding another requires an explicit architectural decision.

| Shell | Scope |
| ----- | ----- |
| [Bash](https://www.gnu.org/software/bash/) | Native Bash configuration and functionality |
| [Zsh](https://www.zsh.org/) | Native Zsh configuration and functionality |
| [Fish](https://fishshell.com/) | Native Fish configuration and functionality |
| [PowerShell](https://github.com/PowerShell/PowerShell) | PowerShell 7+ configuration and functionality |
| [Nushell](https://www.nushell.sh/) | Native Nushell configuration and functionality |

Platform support is documented and validated independently for each shell. Availability and behavior may differ across Linux, macOS, and Windows.

## Dependencies

Install the following tools based on your operating system.

### Arch Linux

```bash
sudo pacman -S zsh eza bat fd fzf zoxide ripgrep
```

### Ubuntu

```bash
sudo apt install zsh eza bat fd-find fzf ripgrep

# Install zoxide separately.
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
```

Ubuntu provides `bat` and `fd` under different executable names. Create compatibility symlinks if your configuration expects the standard command names:

```bash
mkdir -p ~/.local/bin

ln -s "$(command -v batcat)" ~/.local/bin/bat
ln -s "$(command -v fdfind)" ~/.local/bin/fd
```

Ensure `~/.local/bin` is included in your `PATH`.

### macOS

```bash
brew install zsh eza bat fd fzf zoxide ripgrep
```

### Optional integrations and tools

| Tool | Purpose | Repository |
| ---- | ------- | ---------- |
| [eza](https://github.com/eza-community/eza) | Enhanced directory listings | https://github.com/eza-community/eza |
| [bat](https://github.com/sharkdp/bat) | Syntax-highlighted file viewing | https://github.com/sharkdp/bat |
| [fd](https://github.com/sharkdp/fd) | Fast file and directory search | https://github.com/sharkdp/fd |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finding and shell integration | https://github.com/junegunn/fzf |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Interactive directory navigation | https://github.com/ajeetdsouza/zoxide |
| [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`) | Fast recursive text search | https://github.com/BurntSushi/ripgrep |

## Repository Structure

Shell implementations and their tests live in separate, parallel directories.

```text
shell-config/
├── shells/
│   ├── bash/
│   ├── zsh/
│   ├── fish/
│   ├── powershell/
│   └── nushell/
├── tests/
│   ├── bash/
│   ├── zsh/
│   ├── fish/
│   ├── powershell/
│   └── nushell/
├── docs/
│   └── architecture/
└── README.md
```

Each shell has its own implementation directory and matching test directory. Shell-specific syntax and conventions stay native to each implementation.

## Development Approach

Development is documentation-first and milestone-based:

1. Establish project conventions and contribution requirements.
2. Define architecture and configuration contracts.
3. Document supported shells, versions, and platforms.
4. Define startup, environment, and module behavior.
5. Establish automated validation and regression testing.
6. Implement shell configurations incrementally.
7. Validate the implementation against documented requirements.

Each milestone has explicit acceptance criteria and validation requirements, and must pass its required checks before work moves to the next milestone.

## Contributing

Contributions must follow the project's architecture, configuration contracts, and coding standards.

Before introducing a module or external integration, establish:

- Its responsibility and expected behavior.
- The shells and platforms it supports.
- Its runtime and executable requirements.
- Its startup and failure behavior.
- Its security and performance implications.
- Its validation and regression tests.

## Architecture Documentation

| Document | Description |
| -------- | ----------- |
| [Architecture Overview](./docs/architecture/overview.md) | High-level architectural overview |
| [Architecture](./docs/architecture/architecture.md) | System architecture and component model |
| [Repository Boundaries](./docs/architecture/repository-boundaries.md) | Internal structure and responsibility boundaries |
| [Shell and Platform Support](./docs/architecture/shell-support.md) | Shell compatibility and platform matrix |
| [Configuration Contract](./docs/architecture/configuration-contract.md) | Configuration ownership and initialization rules |
| [Module Design](./docs/architecture/module-design.md) | Module structure, loading, and contracts |
| [Startup Lifecycle](./docs/architecture/startup-lifecycle.md) | Shell-native startup sequences |
| [Environment Management](./docs/architecture/environment-management.md) | Environment variables and `PATH` management |
| [External Tool Integration](./docs/architecture/external-tool-integration.md) | Optional external-tool integration model |

## Related Projects

Other projects in the HETFS engineering ecosystem:

| Project | Description | Repository |
| ------- | ----------- | ---------- |
| HETFS pwsh-config | PowerShell configuration and shell environment tooling | https://github.com/hetfs/pwsh-config |
| HETFS Neovim Config | Native-first Neovim configuration | https://github.com/hetfs/nvim-config |
| HETFS WezTerm Config | WezTerm terminal emulator configuration | https://github.com/hetfs/wezterm-config |

These projects are maintained independently. Listing them aids discoverability and does not introduce dependencies or expand the scope of HETFS Shell Config.

## License

[LICENSE](./LICENSE) 

---

**Same workflow. Same muscle memory. Any OS.**

HETFS LTD. — Code for a Brighter Future
