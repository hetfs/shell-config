# HETFS Shell Config — Architecture Overview

<div align="center">Native implementations. Explicit ownership. Predictable configuration.</div>

---

## 1. Purpose

HETFS Shell Config provides modular, maintainable, cross-platform configuration for five command-line shells:

- Bash
- Zsh
- Fish
- PowerShell 7+
- Nushell

Each shell is an independent implementation using its native syntax, configuration mechanisms, and runtime capabilities.

This document establishes the project's architectural direction, scope, and component boundaries. Detailed implementation requirements belong in the corresponding architecture documents.

## 2. Project Scope

### 2.1 Supported shells

| Shell      | Minimum version    | Status      |
|------------|--------------------|-------------|
| Bash       | 4.4+               | In progress |
| Zsh        | To be established  | In progress |
| Fish       | To be established  | Planned     |
| PowerShell | 7.0+               | Planned     |
| Nushell    | To be established  | Planned     |

Windows PowerShell 5.1 is not supported.

Development follows this sequence:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

Bash and Zsh must complete their agreed implementation and validation milestones before development proceeds to the remaining shells.

### 2.2 Platform scope

The project targets Linux, macOS, and Windows environments.

Relevant execution environments include:

- Native Linux and macOS
- Native Windows
- Windows Subsystem for Linux (WSL)
- MSYS2
- Git Bash

Compatibility must be validated for each relevant shell and environment combination. Supporting an operating system does not imply that every shell or feature is available on it.

### 2.3 Responsibilities

Shell Config owns native shell-side configuration, including:

- Shell initialization
- Environment variables and session-level `PATH` management
- Functions and aliases
- History and completion
- Interactive behavior and key bindings
- Prompt configuration where assigned to this project
- Optional external-tool integrations
- Shell-specific diagnostics and validation

The project does not own operating system provisioning, package management, application installation, editor configuration, terminal emulator configuration, or external application lifecycle management.

## 3. Architectural Principles

### 3.1 Native implementations

Each shell uses its native configuration language, startup mechanisms, and runtime capabilities. Equivalent features may have different implementations across shells.

### 3.2 Independent shell boundaries

Shell implementations must not depend on another shell's configuration, runtime, variables, or initialization sequence.

The project does not introduce a shared runtime, alias registry, function registry, configuration generator, or cross-shell synchronization layer.

### 3.3 Modular configuration

Configuration is organized by responsibility. Modules should be independently understandable, conditionally loadable, and testable.

### 3.4 Explicit ownership

User-owned configuration is preserved by default. HETFS definitions override conflicting user definitions only when explicitly configured.

### 3.5 Optional integrations

External applications remain optional. Missing or failing integrations must not prevent core configuration or unrelated integrations from loading.

### 3.6 Safe startup

Normal shell startup must not install software, download resources, clone repositories, provision systems, create configuration directories, or modify unrelated application configuration.

### 3.7 Native behavior

The configuration must preserve the target shell's expected startup behavior and execution contexts rather than imposing a universal initialization sequence.

## 4. Logical Architecture

The system consists of the following logical responsibilities:

| Component             | Responsibility                                                        |
|-----------------------|-----------------------------------------------------------------------|
| Shell entry points    | Load configuration through native startup mechanisms.                 |
| Runtime detection     | Identify shell versions, platform, execution environment, and capabilities. |
| Environment management| Configure approved environment values and session paths.              |
| Core configuration    | Provide essential shell behavior, functions, aliases, and native features. |
| Optional integrations | Initialize available external applications.                           |
| Deployment            | Apply declared Shell Config-owned configuration assets.               |
| Validation            | Verify syntax, behavior, compatibility, and configuration contracts.  |

These components define responsibilities, not a mandatory shared loading sequence.

### Component relationships

```mermaid
flowchart TD
    A["Native shell startup"]
    B["Shell-specific entry point"]
    C["Runtime detection"]
    D["Environment management"]
    E["Core configuration"]
    F["Optional integrations"]
    G["Configured shell session"]
    H["Deployment"]
    I["Validation"]

    A --> B
    B --> C
    B --> D
    B --> E
    B --> F
    C --> D
    D --> E
    E --> G
    F --> G

    H -.-> B
    I -.-> B
    I -.-> D
    I -.-> E
    I -.-> F
```

Each shell determines its own initialization order using native mechanisms.

## 5. Repository Organization

Shell implementations use top-level directories.

```
shell-config/
├── bash/
├── zsh/
├── fish/
├── powershell/
├── nushell/
├── tests/
│   ├── bash/
│   ├── zsh/
│   ├── fish/
│   ├── powershell/
│   └── nushell/
├── docs/
│   └── architecture/
├── scripts/
├── .github/
└── README.md
```

Each shell directory contains its native implementation. Its corresponding test directory contains shell-specific validation.

Shared repository resources may include documentation, CI workflows, development tooling, and validation conventions. They must not introduce cross-shell runtime dependencies.

PowerShell profile lifecycle and profile configuration management belong to the separate [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) project. The `powershell/` directory is limited to explicitly assigned integration responsibilities.

## 6. Configuration Ownership and Precedence

Configuration ownership is divided into four categories:

| Owner                | Responsibility                                                    |
|----------------------|-------------------------------------------------------------------|
| Shell Config         | Project-managed shell configuration and integrations.             |
| User                 | Personal configuration, aliases, functions, and overrides.        |
| External application | Native application settings and lifecycle.                        |
| Platform             | Operating system and system-level configuration.                  |

### Command precedence

The project provides an explicit precedence setting:

```sh
HETFS_CONFIG_PRECEDENCE=user
```

| Value    | Behavior                                                                 |
|----------|--------------------------------------------------------------------------|
| `"user"` | Preserve existing user aliases and functions. Default.                   |
| `"hetfs"`| Allow HETFS definitions to override conflicting definitions.             |

Invalid values must warn and fall back to `"user"`.

Each shell implements this policy using native mechanisms. The presence of an external executable does not automatically prevent HETFS aliases or functions from being defined.

Local override mechanisms must be documented only where implemented and validated.

## 7. Environment and External Integrations

### 7.1 Environment management

Environment configuration must preserve inherited and user-provided values unless an explicit override is defined.

`PATH` management must use the target shell's native representation, preserve existing entries, avoid duplicates, and respect platform-specific behavior.

Environment configuration is session-scoped unless a separate deployment contract explicitly authorizes persistent changes.

### 7.2 External integrations

Shell Config may provide optional shell-side integrations for applications such as:

- bat
- direnv
- eza
- fd
- fzf
- ripgrep
- starship
- yazi
- zoxide

Each integration must independently detect its prerequisites, respect its execution context, and handle failure without breaking unrelated configuration.

Shell Config does not own these applications' installation, updates, native configuration, themes, or plugins.

## 8. Startup and Deployment

Shell startup follows the native lifecycle of the target shell.

Interactive-only features must not be unnecessarily loaded in non-interactive sessions.

Deployment is separate from startup. Where deployment functionality exists, it must manage only declared Shell Config-owned assets and handle existing user configuration safely.

Normal startup must not perform installation, provisioning, deployment, or unrelated persistent modifications.

## 9. Reliability, Security, and Performance

The architecture requires:

- Idempotent initialization
- Independent optional integrations
- Successful initialization markers only after successful completion
- Clear diagnostics for relevant failures
- No execution of untrusted remote scripts or input
- No unnecessary privileges or exposure of secrets
- Minimal startup process creation and filesystem operations
- Native shell syntax and runtime validation

Compatibility claims must be supported by actual validation evidence. Static syntax checks alone do not establish runtime compatibility.

## 10. Related Projects

| Project                                                                 | Responsibility                                                      |
|-------------------------------------------------------------------------|---------------------------------------------------------------------|
| [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) | PowerShell 7+ profile lifecycle and configuration management.       |
| [HETFS Neovim Config](https://github.com/hetfs/nvim-config)             | Neovim configuration.                                               |
| [HETFS WezTerm Config](https://github.com/hetfs/wezterm-config)         | WezTerm configuration.                                              |
| [HETFS Arch-Hyprland](https://github.com/hetfs/Arch-hyprland)           | Arch Linux installation and Hyprland system setup.                  |
| [HETFS Archdotfiles](https://github.com/hetfs/archdotfiles)             | User-level dotfiles and chezmoi management.                         |

These projects maintain separate ownership boundaries. Integration must not duplicate their responsibilities.

## 11. Architecture Documentation

| Document                                                              | Purpose                                                    |
|-----------------------------------------------------------------------|------------------------------------------------------------|
| [System Architecture](./architecture.md)                              | Components, dependencies, and architectural constraints.   |
| [Configuration Contract](./configuration-contract.md)                 | Configuration ownership and initialization requirements.   |
| [Repository Boundaries](./repository-boundaries.md)                   | Project scope and ownership boundaries.                    |
| [Module Design](./module-design.md)                                   | Module responsibilities and organization.                  |
| [Startup Lifecycle](./startup-lifecycle.md)                           | Native shell startup behavior.                             |
| [Shell Support](./shell-support.md)                                   | Shell versions and platform compatibility.                 |
| [Environment Management](./environment-management.md)                 | Environment variables and path management.                 |
| [External Tool Integration](./external-tool-integration.md)           | Optional application integrations.                         |
| [Feature Parity](../PARITY.md)                                        | Feature implementation progress.                           |

---

<div align="center">HETFS LTD. — Code for a Brighter Future

Familiar workflows. Native shells. Across platforms.</div>
