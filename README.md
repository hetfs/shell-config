# HETFS Shell Config

**Native, modular shell configuration across platforms.**

![Status](https://img.shields.io/badge/status-active%20development-yellow)
![Shells](https://img.shields.io/badge/shells-Bash%20%7C%20Zsh%20in%20progress-blue)
![Organization](https://img.shields.io/badge/organization-HETFS%20LTD.-black)

## Overview

HETFS Shell Config provides maintainable, modular configurations for command-line shells. Each uses its shell's native language and startup conventions, with consistent engineering standards rather than forced uniformity.

> **Note:** The project is under active development and has no published release yet.

## Shell Support

| Shell | Minimum version | Status |
|---|---|---|
| Bash | 4.4 | In progress |
| Zsh | To be defined | In progress |
| Fish | To be defined | Planned |
| PowerShell | 7.0 | Planned |
| Nushell | To be defined | Planned |

Linux, macOS, and Windows environments are targets, not yet compatibility guarantees. Each shell is validated per platform. macOS ships Bash 3.2, so install a newer Bash there.

See [Shell and Platform Support](./docs/architecture/shell-support.md).

## Getting Started

Each guide covers requirements, setup, configuration, integrations, and validation:

- [Bash](./bash/README.md)
- [Zsh](./zsh/README.md)

## Design Principles

- **Native:** Respect each shell's design and conventions.
- **Modular:** Give each module a clear responsibility.
- **Portable:** Handle platform differences explicitly.
- **Optional integrations:** Never require external tools.
- **Safe startup:** Keep provisioning separate.
- **User ownership:** Preserve user-managed configuration.
- **Validated:** Test before claiming compatibility.

## Documentation

- [Architecture Overview](./docs/architecture/overview.md)
- [Configuration Contract](./docs/architecture/configuration-contract.md)
- [Repository Boundaries](./docs/architecture/repository-boundaries.md)
- [Module Design](./docs/architecture/module-design.md)
- [Startup Lifecycle](./docs/architecture/startup-lifecycle.md)
- [Feature Parity](./docs/PARITY.md)
- [Changelog](./CHANGELOG.md)

## Contributing and Security

Read the [Contributing Guide](./CONTRIBUTING.md) before submitting changes. To report a vulnerability privately, follow the [Security Policy](./SECURITY.md).

## Related Projects

| Project | Purpose |
|---|---|
| [pwsh-config](https://github.com/hetfs/pwsh-config) | PowerShell configuration |
| [nvim-config](https://github.com/hetfs/nvim-config) | Neovim configuration |
| [wezterm-config](https://github.com/hetfs/wezterm-config) | WezTerm configuration |

## License

[MIT License](./LICENSE)

---

*Familiar workflows. Native shells. Across platforms.*

**HETFS LTD.** Code for a Brighter Future.
