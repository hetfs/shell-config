# HETFS Shell Config

**Native, modular shell configuration across platforms.**

![Status](https://img.shields.io/badge/status-active%20development-yellow)
![Shells](https://img.shields.io/badge/shells-Bash%20%7C%20Zsh%20in%20progress-blue)
![Organization](https://img.shields.io/badge/organization-HETFS%20LTD.-black)

## Overview

HETFS Shell Config provides maintainable, modular configurations for command-line shells. Each implementation uses the shell's native language and startup conventions, while following consistent standards for configuration, organization, and validation.

> **Development status:** Active development; no release has been published yet.

## Supported Shells

| Shell | Minimum version | Status |
|---|---|---|
| Bash | 4.4 | In progress |
| Zsh | Not yet defined | In progress |
| Fish | Not yet defined | Planned |
| PowerShell | 7.0 | Planned |
| Nushell | Not yet defined | Planned |

Linux, macOS, and Windows are target platforms, not compatibility guarantees. Support is validated for each shell on each platform.

> macOS includes Bash 3.2; install Bash 4.4 or newer to use the supported configuration.

For platform requirements and compatibility details, see [Shell and Platform Support](./docs/architecture/shell-support.md).

## Getting Started

Each shell guide covers prerequisites, installation, configuration, integrations, and validation:

- [Bash](./bash/README.md)
- [Zsh](./zsh/README.md)

## Design Principles

- **Native:** Use each shell's conventions and capabilities rather than introducing a common abstraction.
- **Modular:** Keep modules focused on a clear responsibility.
- **Portable:** Make platform differences explicit and manageable.
- **Optional integrations:** Avoid requiring external tools.
- **Safe startup:** Keep provisioning separate from interactive shell startup.
- **User ownership:** Preserve configuration managed by the user.
- **Validated:** Verify behavior before documenting platform or shell compatibility.

## Documentation

- [Architecture Overview](./docs/architecture/overview.md)
- [Configuration Contract](./docs/architecture/configuration-contract.md)
- [Repository Boundaries](./docs/architecture/repository-boundaries.md)
- [Module Design](./docs/architecture/module-design.md)
- [Startup Lifecycle](./docs/architecture/startup-lifecycle.md)
- [Feature Parity](./docs/PARITY.md)
- [Changelog](./CHANGELOG.md)

## Contributing and Security

Before submitting a change, review the [Contributing Guide](./CONTRIBUTING.md). To report a vulnerability privately, follow the [Security Policy](./SECURITY.md).

## Related Projects

| Project | Purpose |
|---|---|
| [pwsh-config](https://github.com/hetfs/pwsh-config) | PowerShell configuration |
| [nvim-config](https://github.com/hetfs/nvim-config) | Neovim configuration |
| [wezterm-config](https://github.com/hetfs/wezterm-config) | WezTerm configuration |

## License

Released under the [MIT License](./LICENSE).

---

*Familiar workflows. Native shells. Across platforms.*

## **HETFS LTD.** Code for a Brighter Future.
