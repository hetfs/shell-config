<div align="center">

# Shell Config System Architecture

</div>

---

## 1. Purpose

This document defines the system architecture of HETFS Shell Config.

It translates the architectural principles established in **Architecture Overview** ([`overview.md`](./overview.md)) into a logical component model that guides repository organization, implementation, integration, and testing.

The architecture covers five supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Fish](https://fishshell.com/)
- [Nushell](https://www.nushell.sh/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Zsh](https://www.zsh.org/)

Each shell remains an independent configuration target with native implementation conventions.

## 2. Architecture Principles

The implementation must follow these principles.

### 2.1 Shell isolation

Each shell has its own configuration boundary.

A shell-specific implementation must not be loaded by another shell or depend on another shell's runtime.

### 2.2 Separation of concerns

Configuration responsibilities must be separated into logical components.

Platform detection, environment initialization, optional integrations, and shell-specific behavior must not become tightly coupled.

### 2.3 Explicit dependencies

Components must declare their prerequisites.

A component must not assume that an external executable, environment variable, filesystem path, or shell feature exists.

### 2.4 Native implementation

Each component must use the native capabilities and configuration mechanisms of its target shell.

Shared functionality does not justify introducing a cross-shell runtime abstraction.

### 2.5 Minimal startup overhead

Shell initialization must avoid unnecessary work.

Expensive operations must be deferred until they are needed or moved outside interactive startup.

### 2.6 Independent validation

Components must be testable without requiring the entire configuration system to be loaded.

## 3. Logical System Model

The system consists of six logical architectural layers.

1. Shell entry points.
2. Runtime and platform detection.
3. Environment initialization.
4. Core shell configuration.
5. Optional integrations.
6. Validation and deployment support.

These layers describe responsibilities, not mandatory directories or files.

## 4. Component Architecture

### 4.1 Shell entry points

Each supported shell has a native configuration entry point.

**Responsibilities:**

- Establish the shell-specific initialization context.
- Load the appropriate configuration components.
- Preserve native startup behavior.
- Avoid loading configuration intended for another shell.
- Handle initialization failures predictably.

**Requirements:**

- Entry points must remain shell-native.
- Startup must not perform installation or update operations.
- Loading must not require network access.
- Optional configuration failures must not unnecessarily prevent startup.

### 4.2 Runtime and platform detection

This component identifies the execution environment.

**Responsibilities:**

- Identify the operating system.
- Identify the active shell and version.
- Determine relevant environment capabilities.
- Resolve supported configuration locations.
- Detect optional executable availability.

Detection must distinguish between operating system identity and available capabilities.

For example, the presence of a Windows environment does not guarantee that a particular Windows executable or subsystem is available.

**Requirements:**

- Use native and reliable detection mechanisms.
- Avoid hardcoded user-specific paths.
- Avoid assuming that environment variables are always defined.
- Avoid repeated expensive discovery operations.
- Make unsupported environments explicit.

### 4.3 Environment initialization

This component establishes the environment required by the shell configuration.

**Responsibilities may include:**

- Environment variable initialization.
- User-level executable path integration.
- Locale-related configuration where appropriate.
- Shell-specific environment setup.
- Project-specific environment initialization when explicitly supported.

**Requirements:**

- Preserve existing user environment values unless an explicit override is documented.
- Avoid adding duplicate path entries.
- Avoid overwriting unrelated environment configuration.
- Respect operating system path conventions.
- Keep environment changes scoped to the current shell process unless another behavior is explicitly documented.

### 4.4 Core shell configuration

Core configuration contains the essential interactive behavior of each shell.

**Responsibilities may include:**

- Shell options.
- Functions.
- Aliases.
- Key bindings.
- Command completion.
- Interactive behavior.
- History configuration.
- Prompt configuration where owned by the project.

Core configuration must not depend on optional external tools to remain functional.

**Requirements:**

- Use native shell mechanisms.
- Keep related configuration responsibilities logically separated.
- Document non-default shell behavior.
- Avoid unnecessary global command overrides.
- Preserve expected native command behavior unless an override is intentional and documented.

### 4.5 Optional integrations

This component provides integrations with external tools.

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

These tools are optional integration targets, not required project dependencies.

**Responsibilities:**

- Detect available executables.
- Validate required capabilities.
- Initialize supported integrations.
- Respect tool-specific configuration ownership.
- Skip unavailable integrations safely.

**Requirements:**

- Never assume an executable is installed.
- Do not install or update tools during shell startup.
- Do not overwrite external tool configuration without explicit ownership.
- Avoid initializing integrations in unsupported shells.
- Keep integration failures isolated from core shell functionality.

### 4.6 Validation and deployment support

This component defines the mechanisms used to verify and deploy configuration.

**Responsibilities:**

- Validate configuration syntax.
- Verify module loading behavior.
- Check compatibility declarations.
- Detect configuration regressions.
- Validate deployment behavior where deployment is implemented.
- Verify that repository changes preserve documented ownership boundaries.

Deployment functionality must remain separate from normal shell startup.

It must also respect existing user configuration and avoid destructive operations.

## 5. Dependency Relationships

The architecture follows a controlled dependency direction.

```mermaid
flowchart TD
    A["Native shell entry point"]
    B["Runtime and platform detection"]
    C["Environment initialization"]
    D["Core shell configuration"]
    E["Optional integrations"]
    F["Interactive shell session"]
    G["Validation and deployment support"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F

    G -. "Validates" .-> A
    G -. "Validates" .-> B
    G -. "Validates" .-> C
    G -. "Validates" .-> D
    G -. "Validates" .-> E
