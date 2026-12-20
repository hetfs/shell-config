<div align="center">

# Shell Config Architecture Overview

</div>

---

## 1. Purpose

HETFS Shell Config provides a modular, cross-platform approach to managing shell configurations across supported operating systems and development environments.

The project supports five shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Fish](https://fishshell.com/)
- [Nushell](https://www.nushell.sh/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Zsh](https://www.zsh.org/)

Its primary responsibility is to define and maintain shell-specific configuration, functionality, and integration contracts while preserving the native behavior of each shell.

This document establishes the architectural direction and boundaries that guide implementation.

## 2. Architectural Objectives

The architecture must satisfy the following objectives.

### 2.1 Cross-platform compatibility

Support Linux, macOS, and Windows where the selected shell and its capabilities are available.

Platform-specific behavior must be isolated and explicitly detected.

The architecture must not assume that:

- Every shell is installed on every operating system.
- Executables share identical names or locations across platforms.
- Filesystem paths follow the same conventions.
- Environment variables behave identically across shells.
- A feature available on one platform is available on another.

### 2.2 Shell-native implementation

Each shell must retain its native configuration language, startup conventions, and execution model.

Shared architectural principles must not become an abstraction that hides important differences between shells.

### 2.3 Modularity

Configuration responsibilities must be separated into logical modules.

A module should have:

- One clearly defined responsibility.
- Explicit prerequisites.
- Predictable loading behavior.
- Documented platform and shell compatibility.
- A defined failure strategy.
- Appropriate validation coverage.

### 2.4 Safe execution

Configuration loading must be predictable and non-destructive.

Normal shell startup must not:

- Install or update software.
- Download remote dependencies.
- Modify unrelated configuration files.
- Perform destructive filesystem operations.
- Require network connectivity.
- Assume administrative privileges.

Installation and deployment operations must remain separate from normal shell initialization.

### 2.5 Maintainability

The project must favor understandable configuration, explicit ownership, minimal dependencies, and automated validation.

Complexity should be introduced only when it solves a documented architectural problem.

## 3. System Scope

### 3.1 In scope

HETFS Shell Config owns:

- Shell-specific configuration.
- Shell startup configuration.
- Environment initialization within supported shells.
- Shell functions and aliases.
- Shell-specific command completion.
- Prompt integration.
- Interactive shell behavior.
- Shell-specific key bindings.
- Shell-aware command integration.
- Platform and capability detection required by shell configuration.
- Configuration validation and regression tests.

Each capability must be implemented only where the target shell supports it.

### 3.2 Out of scope

The following responsibilities do not belong to this repository:

- Installing or managing operating systems.
- Managing system packages and system dependencies.
- Managing Neovim configuration.
- Managing terminal emulator configuration.
- Implementing application-specific configuration unrelated to shell behavior.
- Automatically installing or updating external command-line tools during shell startup.
- Replacing the native configuration model of supported shells.

External tools may be detected and integrated when available. Their installation and lifecycle must remain with the appropriate owner.

## 4. Supported Shell Architecture

Each supported shell is an independent configuration target.

| Shell | Configuration model | Minimum version policy | Official link |
| --- | --- | --- | --- |
| **Bash** | Native Bash configuration | To be established | [Bash](https://www.gnu.org/software/bash/) |
| **Fish** | Native Fish configuration | To be established | [Fish](https://fishshell.com/) |
| **Nushell** | Native Nushell configuration | To be established | [Nushell](https://www.nushell.sh/) |
| **PowerShell** | Native PowerShell configuration | PowerShell 7+ | [PowerShell](https://github.com/PowerShell/PowerShell) |
| **Zsh** | Native Zsh configuration | To be established | [Zsh](https://www.zsh.org/) |

Minimum versions must be explicitly documented before implementation is considered stable.

The project must not claim support for a shell version or operating system without corresponding validation.

### 4.1 Independent shell behavior

Each shell may implement equivalent capabilities using different mechanisms.

For example:

- [Bash](https://www.gnu.org/software/bash/) and [Zsh](https://www.zsh.org/) may use different completion and prompt initialization mechanisms.
- [Fish](https://fishshell.com/) has its own configuration language and completion model.
- [Nushell](https://www.nushell.sh/) uses structured data and its own native configuration model.
- [PowerShell](https://github.com/PowerShell/PowerShell) uses its own profile and module system.

These differences are intentional and must remain visible in the implementation.

### 4.2 Shared conventions

The project may define common conventions for:

- Module organization.
- Naming.
- Documentation.
- Compatibility declarations.
- Error handling.
- Validation.
- Release management.

Shared conventions must not require identical implementation across all five shells.

## 5. Logical Architecture

The system is organized around five logical responsibilities.

### 5.1 Shell configuration

Contains native configuration for each supported shell.

Responsibilities include:

- Shell initialization.
- Environment configuration.
- Interactive behavior.
- Functions and aliases.
- Completion and key bindings.
- Shell-specific integrations.

### 5.2 Platform detection

Determines the operating system and relevant environment capabilities.

Detection must use reliable native mechanisms and must not rely solely on shell names, directory assumptions, or hardcoded executable paths.

Platform detection must distinguish between:

- Operating system.
- Shell environment.
- Available executables.
- Optional capabilities.
- User-level configuration paths.

### 5.3 Module initialization

Controls how optional configuration components are loaded.

The initialization process must:

- Identify the current shell.
- Establish the supported runtime environment.
- Load required configuration components.
- Check optional capabilities before integration.
- Handle unavailable optional components safely.

The exact loading mechanism is shell-specific and will be defined in the configuration contract.

### 5.4 External tool integration

Provides optional integration with compatible command-line tools.

Examples include:

- [bat](https://github.com/sharkdp/bat) — `cat` clone with syntax highlighting
- [direnv](https://github.com/direnv/direnv) — per-directory environment loader
- [eza](https://github.com/eza-community/eza) — modern replacement for `ls`
- [fd](https://github.com/sharkdp/fd) — simple, fast, and user-friendly alternative to `find`
- [fzf](https://github.com/junegunn/fzf) — general-purpose command-line fuzzy finder
- [ripgrep](https://github.com/BurntSushi/ripgrep) — line-oriented search tool
- [starship](https://github.com/starship/starship) — cross-shell prompt
- [yazi](https://github.com/sxyazi/yazi) — fast terminal file manager
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter `cd` command

These are integration examples, not mandatory dependencies.

The project must:

- Detect whether an executable is available.
- Avoid assuming a particular installation method.
- Avoid modifying external tool configuration without an explicit ownership agreement.
- Preserve normal shell behavior when an optional tool is unavailable.
- Document shell and platform compatibility.

### 5.5 Validation

Provides automated checks for configuration quality and compatibility.

Validation should cover:

- Syntax correctness.
- Shell-specific configuration rules.
- Module loading behavior.
- Platform-specific assumptions.
- Optional dependency handling.
- Startup regressions.
- Idempotent deployment behavior where deployment is implemented.

## 6. Configuration Lifecycle

The intended configuration lifecycle consists of the following stages:

1. **Discovery** — Identify the active shell, platform, and relevant runtime capabilities.
2. **Initialization** — Establish the shell's required environment.
3. **Loading** — Load applicable native configuration components.
4. **Integration** — Initialize optional tools when their prerequisites are satisfied.
5. **Operation** — Provide the configured interactive shell experience.
6. **Validation** — Verify configuration behavior through automated tests and supported environments.

Normal shell startup must remain independent of installation and update workflows.

The lifecycle must not make optional integrations mandatory for the shell to start successfully.

## 7. Configuration Safety and Reliability

### 7.1 Graceful degradation

An unavailable optional executable must not prevent normal shell startup.

Optional integrations should be skipped with appropriate behavior when their prerequisites are missing.

### 7.2 Explicit failures

Required configuration failures must be distinguishable from optional integration failures.

The implementation must avoid silently hiding errors that affect core shell functionality.

### 7.3 Idempotency

Repeated configuration deployment must not produce unnecessary changes.

Where deployment functionality is implemented, it must:

- Detect existing configuration.
- Respect documented ownership boundaries.
- Avoid overwriting unmanaged user data.
- Avoid unnecessary writes.
- Validate configuration before applying changes.

### 7.4 Startup performance

Interactive shell startup should remain efficient.

Configuration modules should avoid unnecessary process creation, repeated executable discovery, expensive filesystem operations, and network access.

Performance-sensitive initialization should be measured rather than optimized through unsupported assumptions.

## 8. Repository Ownership and Integration

HETFS Shell Config operates within an ecosystem of independently maintained repositories.

| Repository | Architectural responsibility |
| --- | --- |
| **[hetfs/shell-config](https://github.com/hetfs/shell-config)** | Native configuration for Bash, Fish, Nushell, PowerShell, and Zsh |
| **[hetfs/pwsh-config](https://github.com/hetfs/pwsh-config)** | Dedicated PowerShell 7+ profile configuration and management |
| **[hetfs/nvim-config](https://github.com/hetfs/nvim-config)** | Neovim configuration |
| **[hetfs/wezterm-config](https://github.com/hetfs/wezterm-config/blob/main/README.md)** | WezTerm terminal emulator configuration |

### 8.1 Ownership rules

- Shell Config owns shell behavior and native shell configuration.
- `pwsh-config` owns its dedicated PowerShell profile implementation.
- Neovim configuration remains independently maintained.
- WezTerm configuration is maintained in `wezterm-config`.
- Integration must use explicit contracts rather than duplicated ownership.

### 8.2 PowerShell boundary

PowerShell is an official Shell Config target, but that does not transfer ownership of the dedicated PowerShell profile implementation.

PowerShell-specific configuration in Shell Config must have a clearly documented responsibility and must not duplicate the profile management system owned by `pwsh-config`.

The integration contract between the two repositories must be defined before implementation.

### 8.3 Terminal emulator boundary

Shell Config must not become a competing terminal emulator configuration repository.

WezTerm configuration remains owned by `wezterm-config`.

Shell Config may provide shell-specific integration points where needed, but terminal emulator configuration and ownership must remain explicit.

## 9. Security Considerations

Configuration is executable code and must be treated accordingly.

The architecture requires:

- No automatic execution of untrusted remote scripts.
- No automatic remote dependency installation during startup.
- No unnecessary privilege escalation.
- No exposure of secrets through shell configuration.
- Safe handling of user-controlled environment variables.
- Validation of external executable availability before integration.
- Clear separation between configuration loading and deployment operations.

Security-sensitive behavior must be documented and tested.

## 10. Testing and Compatibility

Compatibility must be established through evidence.

The project should validate each supported shell against its declared minimum version and supported operating systems.

Testing should include:

| Test area | Expected validation |
| --- | --- |
| Syntax | Native shell parser accepts configuration |
| Initialization | Configuration loads without unexpected errors |
| Platform detection | Correct operating system and environment identification |
| Optional integrations | Missing tools do not break startup |
| Module isolation | Individual modules can be validated independently |
| Regression | Existing shell behavior remains functional |
| Deployment | Repeated deployment does not introduce unnecessary changes |
| Startup performance | Initialization overhead remains within defined limits |

A shell or platform must not be marked supported solely because its configuration appears syntactically valid.

## 11. Architectural Decisions

The following decisions establish the initial architectural direction.

| Decision | Direction |
| --- | --- |
| Official shell scope | Bash, Fish, Nushell, PowerShell, and Zsh |
| PowerShell compatibility | PowerShell 7+ |
| Configuration model | Native configuration per shell |
| Architecture | Modular and shell-aware |
| Platform strategy | Explicit detection and validated compatibility |
| Optional tools | Capability-based integration |
| Startup behavior | No installation, downloads, or destructive operations |
| PowerShell profile ownership | Remains with `pwsh-config` |
| Terminal emulator ownership | Remains with `wezterm-config` |
| Development process | Documentation-first, milestone-based |

Unspecified implementation details must be decided in the relevant architecture documents rather than assumed during implementation.

## 12. Future Architecture Documents

The following documents define the next level of architectural detail.

| Document | Responsibility |
| --- | --- |
| `architecture.md` | Component architecture, relationships, and responsibilities |
| `shell-support.md` | Shell versions, operating system support, and compatibility policy |
| `configuration-contract.md` | Loading, initialization, module, and configuration ownership contracts |
| `repository-boundaries.md` | Detailed integration and ownership rules |

These documents must remain consistent with this overview.

## 13. Acceptance Criteria

This architecture overview is accepted when:

- The five official shells are explicitly defined and linked.
- Project scope and exclusions are documented.
- Shell-native implementation is an architectural requirement.
- Platform and capability detection are explicit responsibilities.
- Configuration startup is separated from installation and deployment.
- Optional integrations follow graceful-degradation rules.
- Repository ownership boundaries are documented.
- Security, reliability, and validation requirements are established.
- Future architecture documents have clearly defined responsibilities.

---

<div align="center">

**HETFS LTD. — Code for a Brighter Future**

</div>
