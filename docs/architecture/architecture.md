# HETFS Shell Config — System Architecture

Native implementations. Explicit ownership. Independent components.

| Field        | Value                |
|--------------|----------------------|
| Project      | HETFS Shell Config   |
| Document     | System Architecture  |
| Status       | Proposed             |
| Version      | 1.3                  |
| Last updated | 2026-12-24           |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Architectural Principles](#2-architectural-principles)
3. [System Scope](#3-system-scope)
4. [Logical Architecture](#4-logical-architecture)
5. [Repository Organization](#5-repository-organization)
6. [Component Responsibilities](#6-component-responsibilities)
7. [Component Dependencies](#7-component-dependencies)
8. [Shell-Specific Architecture](#8-shell-specific-architecture)
9. [Module Architecture](#9-module-architecture)
10. [External Tool Integration](#10-external-tool-integration)
11. [Configuration Ownership and Precedence](#11-configuration-ownership-and-precedence)
12. [Environment and Platform Management](#12-environment-and-platform-management)
13. [Startup and Execution Context](#13-startup-and-execution-context)
14. [Deployment Boundary](#14-deployment-boundary)
15. [Failure Handling and Reliability](#15-failure-handling-and-reliability)
16. [Performance Architecture](#16-performance-architecture)
17. [Security Architecture](#17-security-architecture)
18. [Testing and Validation Architecture](#18-testing-and-validation-architecture)
19. [Architectural Constraints](#19-architectural-constraints)
20. [Decisions and Open Items](#20-decisions-and-open-items)
21. [Acceptance Criteria](#21-acceptance-criteria)
22. [Related Documents](#22-related-documents)

---

## 1. Purpose

This document defines the system architecture of HETFS Shell Config.

It establishes the logical components, ownership boundaries, dependency rules, and validation responsibilities that guide implementation across the project's five officially supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Zsh](https://www.zsh.org/)
- [Fish](https://fishshell.com/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Nushell](https://www.nushell.sh/)

Each shell is an independent configuration target. Implementations use native syntax, startup mechanisms, environment models, and runtime capabilities.

This document defines architectural requirements. It does not establish that a proposed component, feature, platform combination, or deployment mechanism has been implemented or validated.

## 2. Architectural Principles

### 2.1 Native implementation

Each shell uses its own native configuration language and runtime mechanisms.

Shared architectural requirements do not justify a shared cross-shell runtime, configuration generator, alias registry, or synchronization layer.

### 2.2 Shell isolation

A shell implementation must not depend on another shell's source files, runtime, functions, variables, or initialization sequence.

Equivalent functionality may have different implementations where the shells have different capabilities.

### 2.3 Explicit ownership

Every configuration asset and command definition has an identifiable owner.

User-owned definitions are preserved by default. HETFS definitions take precedence only when the user explicitly selects that policy.

### 2.4 Separation of concerns

Environment management, core shell behavior, optional integrations, deployment, and validation have distinct responsibilities.

A component must not acquire unrelated responsibilities merely because it is convenient to initialize them together.

### 2.5 Optional dependencies

External command-line applications remain optional unless an explicit architecture decision establishes otherwise.

Missing optional applications must not prevent core configuration from loading.

### 2.6 Predictable initialization

Initialization must respect the target shell's native startup behavior and execution context.

The architecture does not impose an identical loading sequence on every shell.

### 2.7 Safe startup

Normal shell startup must not install, update, download, clone, provision, or modify unrelated application configuration.

### 2.8 Independent validation

Components must be testable independently where practical. Validation of one shell must not require loading another shell's implementation.

## 3. System Scope

### 3.1 Official shell scope

| Shell      | Minimum version   | Development status |
|------------|-------------------|--------------------|
| Bash       | 4.4+              | In progress        |
| Zsh        | To be defined     | In progress        |
| Fish       | To be defined     | Planned            |
| PowerShell | 7.0+              | Planned            |
| Nushell    | To be defined     | Planned            |

Minimum versions must be established and validated before compatibility is declared stable.

Windows PowerShell 5.1 is outside the supported scope.

### 3.2 Platform scope

The project targets Linux, macOS, and Windows environments where the selected shell is available.

Platform compatibility must be evaluated independently for relevant environments:

- Native Linux
- Native macOS
- Native Windows
- Windows Subsystem for Linux (WSL)
- MSYS2
- Git Bash

An operating system declaration does not establish support for every shell or execution environment on that operating system.

### 3.3 Development sequence

Implementation follows the approved development order:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

Bash and Zsh must reach the agreed implementation and validation milestones before development moves to Fish, PowerShell 7+, and Nushell.

### 3.4 Responsibilities in scope

The project owns the shell-side behavior assigned to this repository, including:

- Native shell initialization
- Shell-specific environment configuration
- Session-level `PATH` management
- Functions and aliases
- Interactive behavior
- History and completion configuration
- Key bindings
- Prompt initialization where assigned to this project
- Optional external-tool initialization
- Shell-specific diagnostics
- Configuration tests and documentation

Each responsibility must respect the target shell's native behavior and the ownership boundaries of related projects.

### 3.5 Responsibilities outside scope

The following are not general responsibilities of Shell Config:

- Operating system installation and provisioning
- Package manager lifecycle management
- Installing, updating, or removing external applications
- Managing editor configuration
- Managing terminal emulator configuration
- Owning external applications' native configuration files
- Replacing the native configuration models of supported shells
- General-purpose dotfile synchronization

PowerShell profile lifecycle and profile management belong to the separate [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) project. Shell Config must not duplicate that project's ownership.

## 4. Logical Architecture

The architecture defines seven logical responsibilities:

1. Native shell entry points
2. Runtime and platform detection
3. Environment management
4. Core shell configuration
5. Optional external-tool integration
6. Deployment and configuration management
7. Testing and validation

These are conceptual responsibilities, not mandatory runtime layers or a universal initialization pipeline.

A shell may combine responsibilities in a native file, split them across multiple files, or use its own loading mechanism. The implementation must remain understandable and preserve native startup semantics.

### 4.1 Logical component model

```mermaid
flowchart TD
    A["Native shell startup"]
    B["Shell-specific entry point"]
    C["Runtime and platform detection"]
    D["Environment management"]
    E["Core shell configuration"]
    F["Optional integrations"]
    G["Configured shell session"]

    H["Deployment tooling"]
    I["Tests and validation"]

    A --> B
    B --> C
    B --> D
    B --> E
    B --> F

    C --> D
    D --> E
    E --> G
    F --> G

    H -. "Manages declared assets" .-> B
    I -. "Validates" .-> B
    I -. "Validates" .-> C
    I -. "Validates" .-> D
    I -. "Validates" .-> E
    I -. "Validates" .-> F
```

The diagram represents responsibilities and relationships. It does not require every shell to initialize components in this exact order.

### 4.2 Architectural interpretation

- Native shell startup remains controlled by the target shell.
- Shell-specific entry points load only applicable configuration.
- Runtime detection provides information needed by the implementation.
- Environment management changes the current shell process environment.
- Core configuration provides essential shell behavior.
- Optional integrations extend the shell when their prerequisites are available.
- Deployment operates separately from runtime initialization.
- Tests and validation inspect behavior without becoming runtime dependencies.

## 5. Repository Organization

The repository uses top-level shell implementation directories. It does not introduce a `shells/` parent directory.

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

This is the architectural organization model. It does not prescribe every file or directory within each shell implementation.

### 5.1 Shell implementation boundaries

| Directory      | Responsibility                                              |
|----------------|-------------------------------------------------------------|
| `bash/`        | Native Bash configuration                                   |
| `zsh/`         | Native Zsh configuration                                    |
| `fish/`        | Native Fish configuration                                   |
| `powershell/`  | Only explicitly assigned PowerShell-side integration        |
| `nushell/`     | Native Nushell configuration                                |

PowerShell profile lifecycle and general profile configuration remain owned by the separate PowerShell Profile project. The `powershell/` directory must not become a duplicate profile-management implementation.

### 5.2 Test boundaries

| Directory           | Responsibility                                              |
|---------------------|-------------------------------------------------------------|
| `tests/bash/`       | Bash syntax, behavior, and regression tests                 |
| `tests/zsh/`        | Zsh syntax, behavior, and regression tests                  |
| `tests/fish/`       | Fish syntax, behavior, and regression tests                 |
| `tests/powershell/` | Validation of explicitly assigned PowerShell behavior       |
| `tests/nushell/`    | Nushell syntax, behavior, and regression tests              |

Tests must use the native runtime of the shell being tested.

### 5.3 Shared repository resources

The following resources may be shared:

- Documentation
- CI workflows
- Development tooling
- Repository metadata
- Contribution standards
- Static validation conventions
- Test orchestration

Shared resources establish repository-wide conventions. They must not introduce cross-shell runtime dependencies or synchronize shell configuration state.

## 6. Component Responsibilities

### 6.1 Native shell entry points

Each implementation uses its target shell's native startup mechanisms.

**Responsibilities:**

- Establish the appropriate configuration context.
- Load applicable native configuration components.
- Preserve shell startup behavior.
- Distinguish interactive and non-interactive execution.
- Avoid loading incompatible shell code.
- Handle initialization failures predictably.

**Requirements:**

- No installation or update operations
- No network dependency
- No unnecessary persistent changes
- No assumptions that optional tools are installed
- No requirement to load interactive features in non-interactive sessions

### 6.2 Runtime and platform detection

Detection identifies relevant execution characteristics.

**Responsibilities:**

- Identify the active shell and version.
- Identify the operating system and execution environment.
- Detect relevant shell capabilities.
- Identify optional executable availability.
- Resolve supported configuration locations.
- Distinguish platform identity from available capabilities.

**Requirements:**

- Use native detection mechanisms.
- Avoid hardcoded user-specific paths.
- Handle missing environment variables safely.
- Avoid repeated expensive discovery.
- Do not treat an operating system as proof that a capability exists.
- Do not perform provisioning or installation.

### 6.3 Environment management

Environment management establishes shell-session values required by the configuration.

**Responsibilities may include:**

- Approved environment variables
- Session-level `PATH` integration
- Shell-specific environment setup
- Platform-specific path handling
- Preservation of inherited values

**Requirements:**

- Preserve existing user values unless an explicit override is documented.
- Avoid duplicate path entries.
- Respect native path representations.
- Avoid modifying unrelated environment values.
- Keep changes scoped to the current process unless a separate deployment contract explicitly authorizes persistence.
- Avoid creating directories during normal startup.

### 6.4 Core shell configuration

Core configuration provides essential shell behavior.

**Responsibilities may include:**

- Native shell options
- Functions and aliases
- History behavior
- Completion
- Key bindings
- Interactive behavior
- Prompt configuration where owned by the project

**Requirements:**

- Use native shell mechanisms.
- Keep responsibilities focused.
- Preserve existing user definitions by default.
- Document intentional command overrides.
- Avoid depending on optional external applications.
- Avoid unnecessary global command replacements.

### 6.5 Optional integrations

Optional integrations provide shell-side initialization for external applications.

**Responsibilities:**

- Discover available executables.
- Validate required capabilities.
- Initialize supported shell integrations.
- Define related shell functions or aliases where appropriate.
- Respect external application configuration ownership.
- Handle missing or incompatible applications safely.

**Requirements:**

- No automatic installation or updating
- No package-manager assumptions
- No ownership of external application configuration by implication
- Independent enablement and disablement
- Failure isolation from core configuration

### 6.6 Deployment and configuration management

Deployment is responsible for applying declared Shell Config-owned assets where deployment functionality exists.

**Responsibilities may include:**

- Validating source assets
- Resolving documented destinations
- Detecting existing configuration
- Applying declared managed changes
- Reporting conflicts and failures
- Verifying the resulting configuration

Deployment must remain separate from normal shell startup.

### 6.7 Testing and validation

Validation provides evidence that implementations satisfy their contracts.

**Responsibilities:**

- Native syntax validation
- Component behavior tests
- Startup and execution-context tests
- Environment preservation tests
- Optional integration tests
- Ownership and precedence tests
- Platform compatibility validation
- Documentation validation

Validation tools must not become dependencies of normal shell startup.

## 7. Component Dependencies

### 7.1 Dependency direction

Components should depend only on the information and capabilities required to perform their responsibilities.

| Component             | May depend on                                             | Must not depend on                                  |
|-----------------------|-----------------------------------------------------------|-----------------------------------------------------|
| Shell entry point     | Native shell runtime and applicable components            | Another shell's runtime                             |
| Runtime detection     | Native shell and platform capabilities                    | Optional application configuration                  |
| Environment management| Runtime and platform information                          | Application installation lifecycle                  |
| Core configuration    | Native shell capabilities and approved environment        | Optional integrations                               |
| Optional integrations | Native shell, executable, and capability checks           | Unrelated optional integrations                     |
| Deployment            | Declared source and destination contracts                 | Normal startup execution                            |
| Validation            | Test tools and the implementation under test              | Runtime availability of unrelated shells            |

### 7.2 Dependency rules

1. Core configuration must not require optional integrations.
2. An optional integration must not require an unrelated optional integration.
3. Shell implementations must not load or execute another shell's configuration.
4. Platform detection must not require external applications.
5. Deployment must not run implicitly as part of normal startup.
6. Validation must not become a runtime dependency.
7. Modules must not create circular dependencies.
8. A module must not load another module solely to reuse undocumented side effects.

### 7.3 No shared runtime abstraction

The project may share documentation, conventions, and validation standards.

It must not introduce a cross-shell runtime layer that owns or synchronizes:

- Aliases
- Functions
- Shell variables
- Module initialization state
- Command definitions
- Shell-specific configuration files

Each shell implements equivalent policies through its own native mechanisms.

## 8. Shell-Specific Architecture

The architecture recognizes the differences between the five shells.

| Shell          | Native model                                                       | Important considerations                                                  |
|----------------|--------------------------------------------------------------------|---------------------------------------------------------------------------|
| Bash           | Startup files, functions, aliases, arrays, shell options           | Login and interactive modes, startup order, completion                    |
| Zsh            | Startup files, functions, widgets, associative arrays, completion  | `ZDOTDIR`, startup sequence, completion initialization, prompt            |
| Fish           | Native Fish configuration, functions, universal variables, events  | List-based environment, native completions, interactive conditions        |
| PowerShell 7+  | Profiles, functions, modules, object pipeline                      | Profile scope, command discovery, cross-platform behavior                 |
| Nushell        | Native configuration, structured data, environment and config files| Structured values, native commands, version-specific behavior             |

### 8.1 Bash

Bash configuration must support the declared Bash minimum version of 4.4 or newer.

The implementation must distinguish login, interactive, non-interactive, and relevant remote execution contexts.

macOS system Bash 3.2 does not satisfy the project's Bash version requirement.

### 8.2 Zsh

Zsh configuration must follow native startup semantics and use Zsh-native facilities.

The implementation must preserve the distinction between environment setup, login behavior, interactive configuration, and optional integrations.

Zsh configuration must not initialize LF icon variables or impose unnecessary third-party plugin requirements.

### 8.3 Fish

Fish configuration must use native Fish syntax, functions, completion mechanisms, and environment semantics.

Bash or Zsh syntax must not be reused as an implementation shortcut.

### 8.4 PowerShell 7+

PowerShell support is limited to PowerShell 7 or newer.

The separate [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) project owns profile lifecycle and profile configuration management. Any Shell Config PowerShell implementation must have an explicitly assigned responsibility and must not duplicate that project.

Windows PowerShell 5.1 is not supported.

### 8.5 Nushell

Nushell configuration must use its native structured data model, environment handling, and configuration mechanisms.

The implementation must document version-specific behavior and avoid assuming that traditional shell syntax or environment semantics apply.

## 9. Module Architecture

Modules organize configuration by responsibility.

A module should have:

- One clearly defined responsibility
- One target shell
- Explicit prerequisites
- Documented execution contexts
- Defined ownership behavior
- Predictable initialization behavior
- A failure-handling strategy
- Appropriate validation coverage

### 9.1 Logical module categories

| Category        | Responsibility                                            |
|-----------------|-----------------------------------------------------------|
| Core            | Essential shell configuration                             |
| Environment     | Environment variables and session paths                   |
| Completion      | Command and argument completion                           |
| History         | Shell history behavior                                    |
| Interactive     | Interactive behavior and key bindings                     |
| Navigation      | Directory navigation functionality                        |
| Prompt          | Native prompt configuration and integration               |
| Tool integration| Optional external applications                            |
| Diagnostics     | Configuration status and troubleshooting                  |

These are responsibility categories, not a requirement to create identically named modules in every shell.

### 9.2 Module independence

Modules should remain independently understandable and testable.

A completion module must not require a prompt integration to initialize. A navigation integration must not require an unrelated editor integration.

### 9.3 Initialization state

Where a module uses an initialization marker, it must set that marker only after successful initialization.

A failed or partial initialization must not be reported as successful.

Markers and state variables must be native to the target shell. They must not form a shared cross-shell state registry.

### 9.4 Module loading

Each shell must use its native loading conventions.

The implementation must document:

- Entry points
- Loading order
- Required and optional components
- Execution-context restrictions
- Failure behavior
- User override behavior

The architecture does not prescribe one universal loader.

## 10. External Tool Integration

External applications are independent dependencies. Shell Config owns only the shell-side integration explicitly assigned to it.

Examples include:

| Application | Integration purpose                                |
|-------------|----------------------------------------------------|
| [bat](https://github.com/sharkdp/bat)               | Syntax-highlighted file display       |
| [direnv](https://github.com/direnv/direnv)          | Directory-specific environment loading|
| [eza](https://github.com/eza-community/eza)         | Directory listing                     |
| [fd](https://github.com/sharkdp/fd)                 | File discovery                        |
| [fzf](https://github.com/junegunn/fzf)              | Fuzzy finding                         |
| [ripgrep](https://github.com/BurntSushi/ripgrep)    | Text search                           |
| [starship](https://github.com/starship/starship)    | Prompt initialization                 |
| [yazi](https://github.com/sxyazi/yazi)              | Terminal file management              |
| [zoxide](https://github.com/ajeetdsouza/zoxide)     | Directory navigation                  |

These examples do not establish mandatory dependencies or universal support across all shells.

### 10.1 Integration contract

Each implemented integration must document:

1. Supported shells
2. Supported platforms
3. Required executable
4. Minimum version or capability requirements, where applicable
5. Initialization mechanism
6. Execution-context requirements
7. Disable controls
8. Configuration ownership
9. Failure behavior
10. Validation requirements

### 10.2 Integration independence

Each integration must be independently conditional.

A missing or failing application must not prevent unrelated integrations or core shell configuration from loading.

### 10.3 Generated initialization code

Some applications provide shell initialization code through their command-line interface.

Where generated code must be evaluated:

- Verify the executable before invocation.
- Use the correct shell-specific initialization command.
- Validate command success and generated output where practical.
- Avoid evaluating untrusted input.
- Do not set success markers before initialization completes.
- Keep the integration failure isolated.

See [External Tool Integration](./external-tool-integration.md) for the detailed integration contract.

## 11. Configuration Ownership and Precedence

Configuration ownership determines how HETFS definitions interact with existing user definitions.

### 11.1 Ownership categories

| Owner                | Examples                                                    | Rule                                              |
|----------------------|-------------------------------------------------------------|---------------------------------------------------|
| Shell Config         | Project aliases, functions, modules, diagnostics            | Maintained by this repository                     |
| User                 | Personal aliases, functions, overrides, preferences         | Preserved by default                              |
| External application | Native application configuration                            | Remains application-owned                         |
| Platform             | System configuration and platform environment               | Detected and adapted, not provisioned             |

### 11.2 Command precedence policy

Shell Config defines an explicit precedence policy for HETFS-managed aliases and functions:

```sh
HETFS_CONFIG_PRECEDENCE=user
```

The supported values are:

| Value    | Behavior                                                                  |
|----------|---------------------------------------------------------------------------|
| `"user"` | Preserve existing user aliases and functions. This is the default.        |
| `"hetfs"`| Allow HETFS definitions to override conflicting user aliases and functions.|

The selected policy must be established before the relevant configuration modules are loaded.

Invalid values must produce a warning and fall back to `"user"`.

### 11.3 Native implementation requirement

Each shell implements the precedence policy using its native facilities.

The project must not create a shared alias registry, shared function registry, or cross-shell synchronization mechanism to implement this policy.

### 11.4 Scope of precedence

The precedence policy applies to HETFS-managed aliases and functions.

The presence of an external executable does not automatically prevent HETFS from defining an alias or function with the same command name.

User-owned definitions remain protected under the default `"user"` policy.

### 11.5 Local overrides

Where a shell implementation provides a supported local user override mechanism, it must document its location, load order, and conflict behavior.

Do not claim that every shell provides equivalent local override functionality unless that behavior has been implemented and validated.

## 12. Environment and Platform Management

Environment management uses native shell representations.

| Shell          | Native environment model                                    |
|----------------|-------------------------------------------------------------|
| Bash           | Process environment and shell variables                     |
| Zsh            | Process environment and native arrays such as `path`        |
| Fish           | List-based environment variables                            |
| PowerShell     | Environment provider and process environment                |
| Nushell        | Native environment values and structured data               |

### 12.1 Preservation

Existing user and inherited environment values must be preserved unless an explicit policy authorizes an override.

### 12.2 PATH management

`PATH` changes must:

- Use the native representation of the target shell.
- Avoid duplicate entries.
- Preserve unrelated entries.
- Respect platform-specific separators.
- Avoid assuming a directory exists.
- Avoid creating directories during startup.

### 12.3 Platform detection

Platform detection must distinguish operating system identity from execution environment and available capabilities.

For example, WSL, MSYS2, Git Bash, and native Windows are not interchangeable environments.

See [Environment Management](./environment-management.md) for detailed requirements.

## 13. Startup and Execution Context

Each implementation must respect its shell's native startup lifecycle.

Relevant contexts include:

- Login
- Interactive
- Non-interactive
- Remote
- Script execution
- Restricted or special-purpose invocation modes where applicable

Interactive-only functionality must not be loaded unnecessarily in non-interactive contexts.

Startup must not:

- Install or update applications
- Download remote resources
- Clone repositories
- Provision the operating system
- Create configuration directories
- Modify unrelated application configuration
- Require network connectivity

Deployment and provisioning are separate workflows.

See [Startup Lifecycle](./startup-lifecycle.md) for shell-specific startup behavior.

## 14. Deployment Boundary

Deployment and runtime initialization are separate responsibilities.

Deployment functionality, where implemented, must define:

- Source ownership
- Destination ownership
- Managed files and directories
- Existing-file behavior
- Conflict detection
- Idempotency
- Validation before changes
- Failure recovery
- Permission requirements

Deployment must not silently overwrite unmanaged user data.

Normal shell startup must not invoke deployment implicitly.

## 15. Failure Handling and Reliability

### 15.1 Core configuration failures

Failures affecting essential configuration must be visible through appropriate diagnostics.

The implementation must not report successful initialization when a required operation failed.

### 15.2 Optional integration failures

Missing, incompatible, or failing optional applications must be skipped or reported without breaking unrelated configuration.

### 15.3 Partial initialization

A component that fails partway through initialization must not leave misleading success state.

Where rollback is practical and safe, the implementation should restore the component's prior state. Otherwise, it must report the partial failure accurately.

### 15.4 Exit status preservation

Configuration modules must avoid unintentionally changing the status of unrelated commands or operations.

### 15.5 Diagnostics

Diagnostics should identify:

- The affected component
- The failed operation
- Whether core or optional behavior is affected
- A useful corrective action

Diagnostics must not expose secrets or unnecessarily interrupt startup.

## 16. Performance Architecture

Startup performance is an architectural requirement.

Implementations should minimize:

- External process creation
- Repeated executable discovery
- Redundant filesystem checks
- Expensive command substitutions
- Unnecessary module loading
- Repeated initialization
- Work performed in non-interactive sessions

### 16.1 Measurement

Performance should be measured using the native shell runtime.

Measurements should distinguish:

- First startup and repeated startup
- Interactive and non-interactive startup
- Core configuration and optional integrations
- Relevant platforms and shell versions

Numerical performance targets must be established from representative measurements rather than assumptions.

## 17. Security Architecture

Shell configuration is executable code and must be treated accordingly.

**Requirements:**

- Do not execute untrusted remote scripts.
- Do not evaluate untrusted input.
- Do not install dependencies during startup.
- Do not require unnecessary privileges.
- Do not expose credentials or secrets.
- Validate executable discovery and command output.
- Avoid unsafe command construction.
- Avoid executing files from untrusted directories.
- Respect filesystem permissions.
- Keep deployment operations separate from startup.
- Preserve user-owned configuration.

Security requirements must be validated with native and platform-specific tooling.

## 18. Testing and Validation Architecture

Validation must cover syntax, behavior, integration, ownership, and platform compatibility.

### 18.1 Static validation

| Shell          | Native validation           |
|----------------|-----------------------------|
| Bash           | `bash -n`                   |
| Zsh            | `zsh -n`                    |
| Fish           | `fish --no-execute`         |
| PowerShell 7+  | PowerShell parser           |
| Nushell        | Nushell parser              |

Static validation does not establish runtime correctness.

### 18.2 Component validation

Tests should cover:

- Module initialization
- Prerequisite detection
- Missing executable handling
- Invalid configuration values
- Idempotency
- Ownership precedence
- Environment preservation
- Failure isolation
- Interactive and non-interactive behavior

### 18.3 Integration validation

Tests should verify:

- Native startup behavior
- Component loading interactions
- Optional tool initialization
- Prompt and completion interactions
- Command conflicts
- Partial initialization behavior
- Preservation of unrelated shell behavior

### 18.4 Platform validation

Each claimed shell and platform combination must have supporting evidence.

Linux, macOS, native Windows, WSL, MSYS2, and Git Bash must be evaluated as distinct environments where their behavior differs.

### 18.5 Evidence requirements

A test must not be described as passing unless it was executed.

Validation records should identify:

- Shell and version
- Operating system and execution environment
- Command executed
- Exit status
- Result summary
- Skipped tests
- Known limitations

Static, runtime, and platform validation results must be reported separately.

### 18.6 Documentation validation

Documentation must remain consistent with repository implementation and project policy.

Relevant checks include Vale, Markdown linting, link validation, and Docusaurus build validation where applicable.

A proposed architecture document is not evidence that its requirements have been implemented.

## 19. Architectural Constraints

The following constraints are mandatory unless changed through an explicit architecture decision.

1. All five official shells retain native implementation boundaries.
2. Bash and Zsh are completed before development proceeds to Fish, PowerShell 7+, and Nushell.
3. Shell implementations use top-level directories.
4. Shell tests are organized by target shell.
5. No cross-shell runtime abstraction or synchronization layer is introduced.
6. Core configuration remains independent of optional integrations.
7. External applications remain optional unless explicitly approved otherwise.
8. Startup performs no installation, update, download, clone, or provisioning operation.
9. Startup does not create configuration directories or modify unrelated application configuration.
10. User aliases and functions are preserved by default.
11. `HETFS_CONFIG_PRECEDENCE` is implemented natively in each applicable shell.
12. Invalid precedence values fall back to `"user"`.
13. External executables do not automatically block HETFS alias or function definitions.
14. Deployment remains separate from runtime initialization.
15. PowerShell profile lifecycle remains owned by the separate PowerShell Profile project.
16. Optional integration failures do not break unrelated configuration.
17. Initialization markers represent successful initialization only.
18. Compatibility claims require validation evidence.
19. Documentation must distinguish proposed behavior from implemented behavior.

## 20. Decisions and Open Items

The following items require implementation evidence or explicit decisions before stable support is declared.

| Item                        | Current direction                                                 |
|-----------------------------|-------------------------------------------------------------------|
| Bash minimum version        | 4.4+                                                              |
| Zsh minimum version         | To be established                                                 |
| Fish minimum version        | To be established                                                 |
| PowerShell minimum version  | 7.0+                                                              |
| Nushell minimum version     | To be established                                                 |
| Platform compatibility      | Validated per shell and environment                               |
| Command precedence          | `"user"` by default; explicit `"hetfs"` override                  |
| Shared runtime              | Not permitted                                                     |
| Optional integrations       | Independent and failure-tolerant                                  |
| Deployment                  | Separate from startup                                             |
| PowerShell profile ownership| Separate PowerShell Profile project                               |
| Startup performance targets | Establish after representative measurements                       |

Any change to shell scope, ownership, dependencies, startup behavior, or repository organization requires an explicit architectural review.

## 21. Acceptance Criteria

- [ ] Five official shells and their development order are documented.
- [ ] Native shell implementation boundaries are explicit.
- [ ] Repository organization uses top-level shell directories.
- [ ] Logical components and responsibilities are defined.
- [ ] Component dependency rules are explicit.
- [ ] Core configuration is independent of optional integrations.
- [ ] External integration ownership and failure behavior are defined.
- [ ] Command ownership and precedence are documented.
- [ ] Environment and platform responsibilities are defined.
- [ ] Startup and deployment are separate.
- [ ] PowerShell ownership is consistent with the separate PowerShell Profile project.
- [ ] Security and performance requirements are documented.
- [ ] Validation covers all five shells.
- [ ] Related architecture documents agree with this document.

Acceptance of this document establishes an architectural contract. It does not establish implementation or test completion.

## 22. Related Documents

- [Architecture Overview](./overview.md)
- [Configuration Contract](./configuration-contract.md)
- [Repository Boundaries](./repository-boundaries.md)
- [Module Design](./module-design.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-support.md)
- [Environment Management](./environment-management.md)
- [External Tool Integration](./external-tool-integration.md)
- [Feature Parity](../PARITY.md)
- [Contributing Guide](../../CONTRIBUTING.md)
- [Security Policy](../../SECURITY.md)

---

<div align="center">HETFS LTD. — Code for a Brighter Future

Familiar workflows. Native shells. Across platforms.</div>
