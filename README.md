# HETFS Shell Config

**Modular, shell-native configuration for Bash, Zsh, Fish, PowerShell 7+, and Nushell.**

![Status](https://img.shields.io/badge/status-active%20development-yellow)
![Shells](https://img.shields.io/badge/shells-5-blue)
![Organization](https://img.shields.io/badge/organization-HETFS%20LTD.-black)

## Overview

HETFS Shell Config is a consistent, maintainable, and portable approach to configuring shells across operating systems and development environments. It covers configuration, behavior, and shell-native integrations, while each shell keeps its own syntax, startup lifecycle, and conventions.

Bash and Zsh are the current priorities. Fish, PowerShell 7+, and Nushell are in scope but not yet implemented.

## Design Principles

- **Native first:** No shared configuration language, and no requirement that shells behave identically.
- **Modular:** Each module has a defined responsibility and declared prerequisites.
- **Platform-aware:** Platform differences are explicit. WSL and MSYS are not treated as native Windows.
- **Capability detection:** Commands and features are checked before use.
- **Minimal dependencies:** External tools are optional wherever possible.
- **Safe startup:** Loading never installs software, downloads content, creates directories, or changes system settings.
- **Explicit provisioning:** Setup tasks run separately from shell startup.
- **Validated:** Compatibility claims require successful testing.

## Supported Shells

| Shell | Scope | Status |
| --- | --- | --- |
| [Bash](https://www.gnu.org/software/bash/) | Bash 4.4+ | In progress |
| [Zsh](https://www.zsh.org/) | Native Zsh | In progress |
| [Fish](https://fishshell.com/) | Native Fish | Planned |
| [PowerShell](https://github.com/PowerShell/PowerShell) | PowerShell 7+ (not 5.1) | Planned |
| [Nushell](https://www.nushell.sh/) | Native Nushell | Planned |

Adding another shell requires an explicit architectural decision.

The project targets Linux, macOS, and Windows. WSL, MSYS2, Git Bash, and native Windows are evaluated independently. A compatibility target is not a support claim. See [Shell and Platform Support](./docs/architecture/shell-support.md).

## Scope

| In scope | Out of scope |
| --- | --- |
| Shell startup and initialization | General OS configuration |
| Environment and `PATH` management | Package management and software installation |
| Functions, aliases, and abbreviations | Application and editor configuration |
| Options, key bindings, and completion | Terminal emulator configuration |
| Tool initialization at the shell boundary | External plugin maintenance |
| Platform detection, diagnostics, and tests | System-wide user and security policy |

Explicit shell-related provisioning, such as the setup scripts below, is in scope.

## Getting Started

### Bash

See the [Bash documentation](./bash/README.md).

On macOS, run the setup script as a normal user, not with `sudo`:

```bash
bash scripts/macos/setup-bash.sh
```

It requires Homebrew and `sudo` access. It installs or upgrades Bash, registers it in `/etc/shells`, updates your login profile, and makes it your login shell.

### Zsh

See the [Zsh documentation](./zsh/README.md).

```bash
bash setup-zsh.sh
```

This creates a private Zsh state directory and copies existing history if the destination has none. It does not install Zsh or modify startup files.

## Optional Tools

Missing tools never block shell initialization. Install and configure them separately.

| Tool | Purpose |
| --- | --- |
| [eza](https://github.com/eza-community/eza) | Directory listings |
| [bat](https://github.com/sharkdp/bat) | Syntax-highlighted file viewing |
| [fd](https://github.com/sharkdp/fd) | File and directory search |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finding |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Directory navigation |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Recursive text search |
| [Starship](https://github.com/starship/starship) | Cross-shell prompt |

Zsh plugin installation and updates also require Git.

## Repository Structure

```text
shell-config/
├── bash/
│   ├── .bashrc
│   ├── README.md
│   └── modules/
├── zsh/
│   ├── .zshenv
│   ├── .zshrc
│   ├── README.md
│   └── *.zsh
├── tests/
│   └── zsh/
│       └── test-startup.sh
├── scripts/
│   └── macos/
│       └── setup-bash.sh
├── docs/
│   └── architecture/
├── setup-zsh.sh
├── LICENSE
└── README.md
```

This reflects the current repository, not the final planned structure.

## Development

Development is documentation-first and milestone-based. Each milestone has acceptance criteria that must pass before work advances.

**Current sequence:**

1. Complete Bash and Zsh editor integration.
2. Establish the Bash regression suite.
3. Establish the Zsh regression suite, including plugins and widgets.
4. Validate shell and platform combinations.
5. Reconcile documentation and architecture contracts.
6. Complete Bash and Zsh release-readiness checks.
7. Begin the remaining shells.

### Validation

```bash
# Bash
bash -n bash/.bashrc
bash -n scripts/macos/setup-bash.sh
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r -n 1 bash -n

# Zsh
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc
bash -n setup-zsh.sh
find zsh -type f -name '*.zsh' -print0 |
  xargs -0 -r -n 1 zsh -n
```

These check syntax only. Runtime, integration, and cross-platform testing are still required.

## Contributing

Follow the project's architecture, configuration contracts, and coding standards, and preserve native shell behavior. Before adding a module or integration, define its:

- Responsibility and expected behavior
- Supported shells and platforms
- Requirements
- Startup and failure behavior
- Ownership boundaries
- Security and performance implications
- Validation and regression tests

## Architecture Documentation

| Document | Covers |
| --- | --- |
| [Overview](./docs/architecture/overview.md) | High-level architecture |
| [Architecture](./docs/architecture/architecture.md) | Component model |
| [Repository Boundaries](./docs/architecture/repository-boundaries.md) | Structure and responsibilities |
| [Shell Support](./docs/architecture/shell-support.md) | Compatibility policy |
| [Configuration Contract](./docs/architecture/configuration-contract.md) | Ownership and initialization |
| [Module Design](./docs/architecture/module-design.md) | Module structure and loading |
| [Startup Lifecycle](./docs/architecture/startup-lifecycle.md) | Startup sequences |
| [Environment Management](./docs/architecture/environment-management.md) | Variables and `PATH` |
| [External Tool Integration](./docs/architecture/external-tool-integration.md) | Optional tools |

## Related Projects

These are maintained independently and are not dependencies.

| Project | Description |
| --- | --- |
| [pwsh-config](https://github.com/hetfs/pwsh-config) | PowerShell configuration and tooling |
| [nvim-config](https://github.com/hetfs/nvim-config) | Native-first Neovim configuration |
| [wezterm-config](https://github.com/hetfs/wezterm-config) | WezTerm configuration |

## License

[MIT License](./LICENSE)

---

**Familiar workflows. Native shells. Across platforms.**

HETFS LTD. — Code for a Brighter Future
