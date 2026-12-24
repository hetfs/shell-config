# Architecture Overview

Introduces HETFS Shell Config and shows where each architecture decision lives.

**Status:** Proposed

## Project

Modular, native configuration for Bash 4.4+, Zsh, Fish, PowerShell 7+ and Nushell on Linux, macOS and Windows. Support is validated per shell and environment.

Bash and Zsh are in progress. Fish, PowerShell and Nushell are planned.

## Core decisions

- Each shell is implemented natively and independently.
- User configuration is preserved by default.
- External tools are optional.
- Startup never installs, downloads or deploys.

## Boundaries

Shell Config owns shell-side behavior. Profiles, dotfiles, application configuration and system provisioning belong elsewhere. See [Repository Boundaries](./repository-boundaries.md).

## Documentation

| Question | Document |
|---|---|
| What rules apply to every shell? | [System Architecture](./architecture.md) |
| Who wins a definition conflict? | [Configuration Contract](./configuration-contract.md) |
| How are modules structured? | [Module Design](./module-design.md) |
| What happens at startup? | [Startup Lifecycle](./startup-lifecycle.md) |
| How are variables and `PATH` handled? | [Environment Management](./environment-management.md) |
| How are tools integrated? | [External Tool Integration](./external-tool-integration.md) |
| What is supported? | [Shell and Platform Support](./shell-and-platform.md) |
| What is implemented? | [Feature Parity](../PARITY.md) |
