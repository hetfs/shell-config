<div align="center">

# Shell Config System Architecture

**Cross-platform. Modular. Shell-native.**

</div>

---

## 1. Purpose

This document defines the system architecture of HETFS Shell Config.

It translates the principles in the [Architecture Overview](./overview.md) into a logical component model that guides repository organization, implementation, integration, and testing.

The architecture covers five supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Fish](https://fishshell.com/)
- [Nushell](https://www.nushell.sh/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Zsh](https://www.zsh.org/)

Each shell is an independent configuration target with its own native implementation conventions.

## 2. Architecture Principles

The implementation must follow these principles.

### 2.1 Shell isolation

Each shell has its own configuration boundary. A shell-specific implementation must not be loaded by another shell or depend on another shell's runtime.

### 2.2 Separation of concerns

Configuration responsibilities are separated into logical components. Platform detection, environment initialization, optional integrations, and shell-specific behavior must not become tightly coupled.

### 2.3 Explicit dependencies

Components declare their prerequisites. A component must not assume that an external executable, environment variable, filesystem path, or shell feature exists.

### 2.4 Native implementation

Each component uses the native capabilities and configuration mechanisms of its target shell. Shared functionality does not justify a cross-shell runtime abstraction.

### 2.5 Minimal startup overhead

Shell initialization avoids unnecessary work. Expensive operations are deferred until needed or moved outside interactive startup.

### 2.6 Independent validation

Components must be testable without loading the entire configuration system.

## 3. Logical System Model

The system consists of six logical architectural responsibilities:

1. Shell entry points
2. Runtime and platform detection
3. Environment initialization
4. Core shell configuration
5. Optional integrations
6. Validation and deployment support

These are architectural concerns, not mandatory runtime layers or a universal loading sequence. Their implementation may differ between shells to preserve native behavior.

## 4. Repository Structure

The repository uses independent implementation and test directories for each supported shell.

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

### 4.1 Shell implementation boundaries

Each directory under `shells/` contains the native implementation for its shell.

| Directory | Responsibility |
| --------- | -------------- |
| `shells/bash/` | Bash configuration |
| `shells/zsh/` | Zsh configuration |
| `shells/fish/` | Fish configuration |
| `shells/powershell/` | PowerShell 7+ configuration |
| `shells/nushell/` | Nushell configuration |

Implementations preserve their target shell's syntax, conventions, startup behavior, and native capabilities. No shell implementation may depend on another shell's configuration runtime.

### 4.2 Test boundaries

Each shell has a corresponding test directory.

| Directory | Responsibility |
| --------- | -------------- |
| `tests/bash/` | Bash validation and regression tests |
| `tests/zsh/` | Zsh validation and regression tests |
| `tests/fish/` | Fish validation and regression tests |
| `tests/powershell/` | PowerShell validation and regression tests |
| `tests/nushell/` | Nushell validation and regression tests |

Tests validate individual components independently and verify interactions where required.

### 4.3 Repository organization constraints

- Shell implementations remain independent.
- Tests are organized by target shell.
- Shared architectural principles do not require a shared runtime.
- Shell-specific files stay within their implementation boundaries.
- New top-level directories require an explicit architectural justification.
- Documentation lives under `docs/`.

The approved structure establishes repository organization only. It does not prescribe shell-specific configuration filenames, module loading mechanisms, or deployment behavior.

## 5. Component Architecture

### 5.1 Shell entry points

Each supported shell has a native configuration entry point.

**Responsibilities**

- Establish the shell-specific initialization context.
- Load the appropriate configuration components.
- Preserve native startup behavior.
- Avoid loading configuration intended for another shell.
- Handle initialization failures predictably.

**Requirements**

- Entry points remain shell-native.
- Startup performs no installation or update operations.
- Loading requires no network access.
- Optional configuration failures must not unnecessarily prevent startup.

### 5.2 Runtime and platform detection

This component identifies the execution environment.

**Responsibilities**

- Identify the operating system.
- Identify the active shell and version.
- Determine relevant environment capabilities.
- Resolve supported configuration locations.
- Detect optional executable availability.

Detection distinguishes operating system identity from available capabilities. For example, a Windows environment does not guarantee that a particular Windows executable or subsystem is available.

**Requirements**

- Use native and reliable detection mechanisms.
- Avoid hardcoded user-specific paths.
- Never assume an environment variable is defined.
- Avoid repeated, expensive discovery operations.
- Make unsupported environments explicit.

### 5.3 Environment initialization

This component establishes the environment the shell configuration requires.

**Responsibilities may include**

- Environment variable initialization.
- User-level executable path integration.
- Locale-related configuration where appropriate.
- Shell-specific environment setup.
- Project-specific environment initialization when explicitly supported.

**Requirements**

- Preserve existing user environment values unless an explicit override is documented.
- Avoid duplicate path entries.
- Avoid overwriting unrelated environment configuration.
- Respect operating system path conventions.
- Scope environment changes to the current shell process unless other behavior is explicitly documented.

### 5.4 Core shell configuration

Core configuration contains the essential interactive behavior of each shell.

**Responsibilities may include**

- Shell options
- Functions and aliases
- Key bindings
- Command completion
- Interactive behavior
- History configuration
- Prompt configuration, where owned by the project

Core configuration must not depend on optional external tools to remain functional.

**Requirements**

- Use native shell mechanisms.
- Keep related responsibilities logically separated.
- Document non-default shell behavior.
- Avoid unnecessary global command overrides.
- Preserve native command behavior unless an override is intentional and documented.

### 5.5 Optional integrations

This component integrates external tools. Examples:

| Tool | Purpose |
| ---- | ------- |
| [bat](https://github.com/sharkdp/bat) | `cat` clone with syntax highlighting |
| [direnv](https://github.com/direnv/direnv) | Per-directory environment loader |
| [eza](https://github.com/eza-community/eza) | Modern replacement for `ls` |
| [fd](https://github.com/sharkdp/fd) | Simple, fast alternative to `find` |
| [fzf](https://github.com/junegunn/fzf) | General-purpose command-line fuzzy finder |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Line-oriented search tool |
| [starship](https://github.com/starship/starship) | Cross-shell prompt |
| [yazi](https://github.com/sxyazi/yazi) | Terminal file manager |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Smarter directory navigation |

These tools are optional integration targets, not required project dependencies.

**Responsibilities**

- Detect available executables.
- Validate required capabilities.
- Initialize supported integrations.
- Respect tool-specific configuration ownership.
- Skip unavailable integrations safely.

**Requirements**

- Never assume an executable is installed.
- Do not install or update tools during shell startup.
- Do not overwrite external tool configuration without explicit ownership.
- Do not initialize integrations in unsupported shells.
- Keep integration failures isolated from core shell functionality.

### 5.6 Validation and deployment support

This component defines the mechanisms used to verify and deploy configuration.

**Responsibilities**

- Validate configuration syntax.
- Verify module loading behavior.
- Check compatibility declarations.
- Detect configuration regressions.
- Validate deployment behavior where deployment is implemented.
- Verify that repository changes preserve documented configuration boundaries.

Deployment functionality remains separate from normal shell initialization. It respects existing user configuration and avoids destructive operations.

## 6. Dependency Relationships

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

The diagram is a logical dependency model. Actual initialization order may differ where a shell requires a different native sequence.

### 6.1 Dependency rules

- Shell entry points may depend on runtime detection and shell-specific configuration.
- Environment initialization may depend on platform and capability detection.
- Core configuration may depend on the initialized shell environment.
- Optional integrations may depend on core initialization and detected executables.
- Core configuration must not depend on optional integrations.
- Validation tooling may inspect all components but must not become a runtime dependency.

Circular dependencies are prohibited.

## 7. Shell-Specific Architecture

The system must not force all five shells into identical component implementations.

| Shell | Native configuration boundary | Architectural considerations |
| ----- | ----------------------------- | ---------------------------- |
| Bash | Bash startup and configuration files | Startup modes, shell options, completion, interactive behavior |
| Fish | Fish configuration and native functions | Native syntax, universal variables, completions, event handling |
| Nushell | Nushell environment and configuration files | Structured data, native commands, environment configuration |
| PowerShell 7+ | PowerShell profiles and native configuration mechanisms | Profile scopes, modules, command discovery, cross-platform behavior |
| Zsh | Zsh startup and configuration files | Startup sequence, completion system, widgets, prompt initialization |

Exact files, loading sequences, and module conventions are documented in the shell-support and configuration-contract documents.

PowerShell 7+ is a first-class implementation target. It has its own native implementation and validation coverage.

## 8. Module Design

Modules are the primary units of configuration organization. Each module has:

- A defined responsibility
- A target shell
- A documented compatibility range
- Explicit prerequisites
- A predictable initialization contract
- Defined failure behavior
- Appropriate validation

### 8.1 Module categories

| Category | Responsibility |
| -------- | -------------- |
| Completion | Command and argument completion |
| Core | Essential shell configuration |
| Environment | Environment variables and path initialization |
| Interactive | Interactive behavior and user experience |
| Navigation | Directory navigation and related functionality |
| Prompt | Prompt initialization and integration |
| Tool integration | Optional external command-line tools |

These categories describe logical responsibilities. They do not require identical module names or directory structures across shells.

### 8.2 Module independence

A module should not depend on unrelated modules. For example, command completion must not require a prompt integration to initialize successfully. Dependencies are explicit and limited to what the module actually needs.

### 8.3 Module failure handling

Failure behavior reflects module importance.

- Required initialization failures must be visible.
- Optional integration failures remain isolated.
- Missing optional tools must not break shell startup.
- Unsupported features are skipped rather than invoked blindly.

## 9. External Tool Integration Architecture

External tools are independent dependencies. Shell Config integrates with them without owning their installation or configuration lifecycle.

### 9.1 Integration contract

An integration must define:

1. Supported shells
2. Supported operating systems
3. Minimum required tool version, where applicable
4. Executable discovery strategy
5. Initialization requirements
6. Failure behavior
7. Configuration ownership
8. Validation requirements

### 9.2 Configuration ownership

An integration may initialize a tool without owning that tool's configuration files. For example, Shell Config may initialize an available `fzf` integration while leaving the authoritative `fzf` options configuration to its designated owner. The same principle applies to prompt engines, directory navigation tools, and other external utilities.

### 9.3 Integration isolation

Each integration is independently conditional. The absence or failure of one optional tool must not prevent unrelated integrations from loading.

## 10. Configuration and Deployment Boundaries

Configuration deployment is not part of normal shell initialization. The architecture distinguishes between:

- Configuration source
- Configuration deployment
- Runtime initialization
- Interactive shell behavior

Where deployment functionality is introduced, it must define:

- Source and destination ownership
- Existing-file handling
- Conflict detection
- Idempotency
- Failure recovery
- Validation before applying changes

The project must not silently overwrite user-managed configuration.

## 11. Startup Performance Architecture

Startup performance is an architectural requirement. The implementation should minimize:

- External process creation
- Repeated executable discovery
- Redundant filesystem operations
- Expensive command substitutions
- Unnecessary module loading
- Network-dependent operations

Optional integrations initialize only when their capabilities are available.

Performance measurements must be collected in representative environments before numerical startup targets are defined.

## 12. Security Architecture

Shell configuration is executable code and is treated as such. Architectural requirements:

- No automatic remote script execution.
- No automatic dependency installation during startup.
- No unnecessary privilege escalation.
- No hardcoded credentials or secrets.
- Safe handling of user-controlled environment variables.
- Explicit handling of executable discovery.
- Separation of runtime configuration from deployment operations.

External integrations must not be trusted merely because their executables are available.

## 13. Testing Architecture

Testing validates both individual components and their interactions.

### 13.1 Static validation

- Shell syntax
- Configuration formatting
- Repository conventions
- Documentation standards
- Supported shell declarations

### 13.2 Component validation

- Individual module behavior
- Prerequisite detection
- Missing dependency handling
- Failure isolation
- Configuration loading

### 13.3 Integration validation

- Startup behavior
- Component initialization order
- Optional tool integration
- Environment preservation
- Cross-component compatibility

### 13.4 Platform validation

Test supported combinations of shells, versions, and operating systems. A passing syntax check alone does not establish platform compatibility.

## 14. Architectural Constraints

The following constraints are mandatory unless a documented architecture decision changes them.

1. Every supported shell retains a native configuration implementation.
2. Shell-specific configuration must not cross shell boundaries.
3. Core configuration remains independent of optional external tools.
4. Normal shell startup must not install, update, or download dependencies.
5. Platform and capability detection is explicit.
6. Optional integrations fail safely.
7. Deployment remains separate from runtime initialization.
8. User-managed configuration is not overwritten without an explicit ownership contract.
9. Modules have documented responsibilities and prerequisites.
10. All supported configurations have appropriate validation coverage.
11. Shell implementations reside in their corresponding `shells/` directories.
12. Shell tests reside in their corresponding `te
