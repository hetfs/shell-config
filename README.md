# HETFS Shell Config

Native, modular configuration for Bash, Zsh, Fish, PowerShell 7+ and Nushell.

## Status

Active development. No release has been published, and no platform is validated yet.

| Shell | Minimum version | Status |
|---|---|---|
| Bash | 4.4+ | In progress |
| Zsh | Not set | In progress |
| Fish | Not set | Planned |
| PowerShell | 7.0+ | Planned |
| Nushell | Not set | Planned |

macOS ships Bash 3.2, so install 4.4 or newer. See [Shell and Platform Support](./docs/architecture/shell-and-platform.md) for target environments.

## Getting started

- [Bash configuration](./bash/)
- [Zsh configuration](./zsh/)

## Core principles

- Each shell is implemented natively and independently.
- User configuration is preserved by default.
- External tools are optional.
- Shell startup never installs, downloads or deploys.

## Documentation

- [Architecture Overview](./docs/architecture/overview.md): design and all architecture documents
- [Feature Parity](./docs/PARITY.md): implementation gaps
- [Repository Boundaries](./docs/architecture/repository-boundaries.md): ownership and related projects
- [Contributing](./CONTRIBUTING.md)
- [Changelog](./CHANGELOG.md)
- [Security Policy](./SECURITY.md): report vulnerabilities privately

## License

[MIT](./LICENSE)
