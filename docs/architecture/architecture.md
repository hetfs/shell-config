<div align="center">

# Shell Config System Architecture

</div>

*Cross-platform. Modular. Shell-native.*

---

## 1. Purpose

This document defines the system architecture of HETFS Shell Config.

It translates the architectural principles established in the [Architecture Overview](`./overview.md`) into a logical component model that guides repository organization, implementation, integration, and testing.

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

The system consists of six logical architectural layers:

1. Shell entry points.
2. Runtime and platform detection.
3. Environment initialization.
4. Core shell configuration.
5. Optional integrations.
6. Validation and deployment support.

These layers describe architectural responsibilities, not mandatory directories or files.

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
- Avoid repeated, expensive discovery operations.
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

- [bat](https://github.com/sharkdp/bat) — `cat` clone with syntax highlighting.
- [direnv](https://github.com/direnv/direnv) — per-directory environment loader.
- [eza](https://github.com/eza-community/eza) — modern replacement for `ls`.
- [fd](https://github.com/sharkdp/fd) — simple, fast alternative to `find`.
- [fzf](https://github.com/junegunn/fzf) — general-purpose command-line fuzzy finder.
- [ripgrep](https://github.com/BurntSushi/ripgrep) — line-oriented search tool.
- [starship](https://github.com/starship/starship) — cross-shell prompt.
- [yazi](https://github.com/sxyazi/yazi) — terminal file manager.
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter directory navigation.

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

Deployment functionality must remain separate from normal shell initialization.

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
```

This diagram represents the logical initialization model. Actual initialization order may differ where a shell requires a different native sequence.

### 5.1 Dependency rules

- Shell entry points may depend on runtime detection and shell-specific configuration.
- Environment initialization may depend on platform and capability detection.
- Core configuration may depend on initialized shell environment.
- Optional integrations may depend on core initialization and detected executables.
- Core configuration must not depend on optional integrations.
- Validation tooling may inspect all components but must not become a runtime dependency.

Circular dependencies are prohibited.

## 6. Shell-Specific Architecture

The system must not force all five shells into identical component implementations.

| Shell | Native configuration boundary | Architectural considerations |
| --- | --- | --- |
| Bash | Bash startup and configuration files | Startup modes, shell options, completion, interactive behavior |
| Fish | Fish configuration and native functions | Native syntax, universal variables, completions, event handling |
| Nushell | Nushell environment and configuration files | Structured data, native commands, environment configuration |
| PowerShell | PowerShell 7+ profile and native configuration mechanisms | Profile scopes, modules, command discovery, cross-platform behavior |
| Zsh | Zsh startup and configuration files | Startup sequence, completion system, widgets, prompt initialization |

The exact files, loading sequence, and module conventions must be documented in the relevant shell-support and configuration-contract documents.

## 7. Module Design

Modules are the primary units of configuration organization.

Each module should have:

- A defined responsibility.
- A target shell.
- A documented compatibility range.
- Explicit prerequisites.
- A predictable initialization contract.
- Defined failure behavior.
- Appropriate validation.

### 7.1 Module categories

Modules may be classified by responsibility.

| Category | Responsibility |
| --- | --- |
| Completion | Command and argument completion |
| Core | Essential shell configuration |
| Environment | Environment variables and path initialization |
| Interactive | Interactive behavior and user experience |
| Navigation | Directory navigation and related functionality |
| Prompt | Prompt initialization and integration |
| Tool integration | Optional external command-line tools |

These categories describe logical responsibilities. They do not require identical module names or directory structures across shells.

### 7.2 Module independence

A module should not depend on unrelated modules.

For example, command completion must not require a prompt integration to initialize successfully.

Dependencies must be explicit and limited to what the module actually needs.

### 7.3 Module failure handling

Failure behavior must reflect module importance.

- Required initialization failures must be visible.
- Optional integration failures must remain isolated.
- Missing optional tools must not break shell startup.
- Unsupported features must be skipped rather than invoked blindly.

## 8. External Tool Integration Architecture

External tools are independent dependencies.

Shell Config integrates with them without taking ownership of their installation or configuration lifecycle.

### 8.1 Integration contract

An integration must define:

1. Supported shells.
2. Supported operating systems.
3. Minimum required tool version, where applicable.
4. Executable discovery strategy.
5. Initialization requirements.
6. Failure behavior.
7. Configuration ownership.
8. Validation requirements.

### 8.2 Configuration ownership

An integration may initialize a tool without owning that tool's configuration files.

For example, Shell Config may initialize an available `fzf` integration while leaving the authoritative `fzf` options configuration to its designated owner.

The same principle applies to prompt engines, directory navigation tools, and other external utilities.

### 8.3 Integration isolation

Each integration must be independently conditional.

The absence or failure of one optional tool must not prevent unrelated integrations from loading.

## 9. Configuration and Deployment Boundaries

Configuration deployment is not part of normal shell initialization.

The architecture distinguishes between:

- Configuration source.
- Configuration deployment.
- Runtime initialization.
- Interactive shell behavior.

Where deployment functionality is introduced, it must define:

- Source and destination ownership.
- Existing-file handling.
- Conflict detection.
- Idempotency.
- Failure recovery.
- Validation before applying changes.

The project must not silently overwrite user-managed configuration.

## 10. Startup Performance Architecture

Startup performance is an architectural requirement.

The implementation should minimize:

- External process creation.
- Repeated executable discovery.
- Redundant filesystem operations.
- Expensive command substitutions.
- Unnecessary module loading.
- Network-dependent operations.

Optional integrations should only initialize when their capabilities are available.

Performance measurements must be collected in representative environments before defining numerical startup targets.

## 11. Security Architecture

The system must treat shell configuration as executable code.

Architectural requirements include:

- No automatic remote script execution.
- No automatic dependency installation during startup.
- No unnecessary privilege escalation.
- No hardcoded credentials or secrets.
- Safe handling of user-controlled environment variables.
- Explicit handling of executable discovery.
- Separation of runtime configuration from deployment operations.

External integrations must not be trusted merely because their executables are available.

## 12. Testing Architecture

Testing must validate both individual components and their interactions.

### 12.1 Static validation

Verify:

- Shell syntax.
- Configuration formatting.
- Repository conventions.
- Documentation standards.
- Supported shell declarations.

### 12.2 Component validation

Verify:

- Individual module behavior.
- Prerequisite detection.
- Missing dependency handling.
- Failure isolation.
- Configuration loading.

### 12.3 Integration validation

Verify:

- Startup behavior.
- Component initialization order.
- Optional tool integration.
- Environment preservation.
- Cross-component compatibility.

### 12.4 Platform validation

Test supported combinations of shells, versions, and operating systems.

A passing syntax check alone does not establish platform compatibility.

## 13. Architectural Constraints

The following constraints are mandatory unless a documented architecture decision changes them.

1. Every supported shell retains a native configuration implementation.
2. Shell-specific configuration must not cross shell boundaries.
3. Core configuration must remain independent of optional external tools.
4. Normal shell startup must not install, update, or download dependencies.
5. Platform and capability detection must be explicit.
6. Optional integrations must fail safely.
7. Deployment must remain separate from runtime initialization.
8. User-managed configuration must not be overwritten without an explicit ownership contract.
9. Modules must have documented responsibilities and prerequisites.
10. All supported configurations must have appropriate validation coverage.

## 14. Future Architecture Decisions

The following details remain intentionally open:

- Final repository directory structure.
- Shell-specific configuration file locations.
- Module loading mechanisms.
- Shared naming conventions.
- Supported minimum versions for Bash, Fish, Nushell, and Zsh.
- Exact platform compatibility matrix.
- Deployment interface and ownership contract.
- Startup performance targets.
- Release and versioning strategy.

Each decision must be documented before implementation depends on it.

## 15. Acceptance Criteria

This architecture is accepted when:

- All six logical responsibilities are defined.
- Component dependencies are explicit.
- Circular dependencies are prohibited.
- Shell-specific implementations remain independent.
- Optional integrations are isolated from core configuration.
- External tool ownership is clearly separated.
- Runtime initialization and deployment are distinct.
- Startup performance and security requirements are documented.
- Component and integration validation requirements are established.
- Outstanding architectural decisions are tracked.

---

<div align="center">

HETFS LTD. — Code for a Brighter Future

</div>
