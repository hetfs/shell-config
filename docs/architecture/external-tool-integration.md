# External Tool Integration

Optional integrations. Native initialization. Independent failure handling.

| Field        | Value                      |
|--------------|----------------------------|
| Project      | HETFS Shell Config         |
| Document     | External Tool Integration  |
| Status       | Proposed                   |
| Version      | 1.3                        |
| Last updated | 2026-12-24                 |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Scope](#2-scope)
3. [Architectural Principles](#3-architectural-principles)
4. [Supported Shells and Platforms](#4-supported-shells-and-platforms)
5. [Integration Architecture](#5-integration-architecture)
6. [Integration Contract](#6-integration-contract)
7. [Executable Discovery](#7-executable-discovery)
8. [Version and Capability Detection](#8-version-and-capability-detection)
9. [Execution Context](#9-execution-context)
10. [Shell-Specific Integration](#10-shell-specific-integration)
11. [Integration Categories](#11-integration-categories)
12. [Configuration Ownership](#12-configuration-ownership)
13. [Functions, Aliases, and Wrappers](#13-functions-aliases-and-wrappers)
14. [Completion Integration](#14-completion-integration)
15. [Prompt Integration](#15-prompt-integration)
16. [Disable Controls](#16-disable-controls)
17. [Initialization and Idempotency](#17-initialization-and-idempotency)
18. [Failure Handling](#18-failure-handling)
19. [Performance Requirements](#19-performance-requirements)
20. [Security Requirements](#20-security-requirements)
21. [Platform Compatibility](#21-platform-compatibility)
22. [Testing and Validation](#22-testing-and-validation)
23. [Diagnostics](#23-diagnostics)
24. [Architectural Constraints](#24-architectural-constraints)
25. [Acceptance Criteria](#25-acceptance-criteria)
26. [References](#26-references)

---

## 1. Purpose

This document defines how HETFS Shell Config integrates external command-line applications with [Bash](https://www.gnu.org/software/bash/), [Zsh](https://www.zsh.org/), [Fish](https://fishshell.com/), [PowerShell 7+](https://github.com/PowerShell/PowerShell), and [Nushell](https://www.nushell.sh/).

Integrations use each shell's native mechanisms without making Shell Config responsible for the applications themselves.

This document defines architectural requirements. It does not claim that every integration, shell, platform, or capability has been implemented or validated.

## 2. Scope

### 2.1 In scope

- Executable discovery and capability checks
- Native shell initialization
- Aliases, functions, and justified wrappers
- Completion and prompt integration
- Interactive enhancements and key bindings
- Configuration ownership and precedence
- Disable controls and idempotency
- Graceful failure and diagnostics
- Context-aware initialization
- Integration testing and compatibility evidence

### 2.2 Out of scope

- Installing, updating, removing, or packaging applications
- Package and dependency management
- Native application configuration and plugins
- Terminal emulator configuration
- Dotfile deployment and synchronization
- Operating system provisioning
- Application-specific data management

Shell Config owns only the shell-side code that connects a shell to an application.

For example, initializing `zoxide` does not transfer ownership of its executable, database, configuration, or update lifecycle.

## 3. Architectural Principles

| Principle        | Requirement                                                                                  |
|------------------|----------------------------------------------------------------------------------------------|
| Optional         | Integrations are optional unless an explicit decision establishes otherwise.                 |
| Native           | Use documented shell and application interfaces.                                             |
| Independent      | Integrations load and disable independently.                                                 |
| Capability-based | Executable presence does not establish compatibility.                                        |
| Graceful         | Missing tools never block startup or trigger installation.                                   |
| Lightweight      | Avoid unnecessary processes, checks, scans, and blocking work.                               |
| Environment-aware| Respect the established environment without rebuilding `PATH`.                               |
| Owned            | Never silently replace user definitions or application configuration.                        |
| Evidence-based   | Compatibility claims require recorded validation.                                            |

Consistency means consistent contracts and behavior, not identical implementations across shells.

## 4. Supported Shells and Platforms

### 4.1 Official shells

| Shell          | Native integration mechanisms                                    |
|----------------|-------------------------------------------------------------------|
| Bash           | Functions, aliases, completion, prompt hooks                     |
| Zsh            | Functions, aliases, completion, hooks                            |
| Fish           | Functions, abbreviations, completions, events                    |
| PowerShell 7+  | Functions, aliases, argument completers                          |
| Nushell        | Commands, aliases, completions, environment configuration        |

Windows PowerShell 5.1 is out of scope.

### 4.2 Development sequence

Implementation follows the established project sequence:

1. Complete Bash and Zsh.
2. Implement and validate Fish.
3. Implement and validate PowerShell 7+.
4. Implement and validate Nushell.

The existence of a shell directory or architecture contract does not establish implementation completeness.

### 4.3 Platform targets

Linux, macOS, native Windows, WSL, MSYS2, and Git Bash are distinct validation targets.

Each integration declares its supported shells and platforms. Support in one shell does not imply support in another. Upstream application support does not establish HETFS compatibility.

See [Shell and Platform Support](./shell-support.md).

## 5. Integration Architecture

### 5.1 Lifecycle

```mermaid
flowchart TD
    A["Shell startup"] --> B{"Applicable context?"}
    B -->|No| Z["Skip"]
    B -->|Yes| C{"Integration enabled?"}
    C -->|No| Z
    C -->|Yes| D{"Executable available?"}
    D -->|No| Z
    D -->|Yes| E{"Required capabilities available?"}
    E -->|No| Z
    E -->|Yes| F["Generate or prepare initialization"]
    F --> G{"Initialization valid?"}
    G -->|No| H["Report failure"]
    G -->|Yes| I["Initialize integration"]
    I --> J{"Initialization succeeded?"}
    J -->|No| H
    J -->|Yes| K["Register optional features"]
    K --> L["Record successful initialization"]
```

This is a logical model, not a shared loader. An integration may omit stages that do not apply.

### 5.2 Native implementation

Each shell owns its integration implementation, including:

- Executable discovery
- Shell-specific initialization
- Configuration precedence
- Disable controls
- Completion and prompt behavior
- Initialization state
- Error handling

No cross-shell integration engine, alias registry, shared runtime, state service, or synchronization layer is permitted.

### 5.3 Dependencies

An integration MUST document genuine dependencies and initialization order.

Dependencies MUST NOT create circular loading or make optional applications prerequisites for core shell functionality.

## 6. Integration Contract

### 6.1 Required documentation

Every integration MUST document:

| Field            | Description                                                              |
|------------------|---------------------------------------------------------------------------|
| Identifier       | Integration name and application                                         |
| Purpose          | Why the integration exists                                               |
| Executable       | Required application executable                                          |
| Shells and platforms | Declared targets                                                     |
| Contexts         | Login, interactive, and non-interactive behavior                         |
| Requirements     | Versions, capabilities, variables, and prerequisites                     |
| Initialization   | Native initialization mechanism                                          |
| Features         | Functions, aliases, completion, hooks, and prompt behavior               |
| Controls         | Disable and preservation controls                                        |
| Ownership        | Owner of application and shell configuration                             |
| Failure behavior | Expected behavior when initialization fails                              |
| Validation       | Tests, compatibility status, and limitations                             |

### 6.2 Required behavior

Every integration MUST:

1. Use documented application and shell interfaces.
2. Verify executable availability before invoking it.
3. Respect shell, platform, and execution context.
4. Preserve user configuration and existing definitions according to the precedence contract.
5. Avoid assuming installation locations.
6. Avoid network access during startup.
7. Avoid installing or updating applications.
8. Avoid modifying application configuration.
9. Isolate failures from unrelated integrations.
10. Avoid unnecessary startup work.

Integrations MUST follow [Environment Management](./environment-management.md), including its requirements for `PATH`, inherited values, and filesystem behavior.

## 7. Executable Discovery

### 7.1 Native discovery

Use shell-native discovery mechanisms that distinguish external executables from aliases, functions, and built-ins where necessary.

| Shell          | Executable discovery                                          |
|----------------|---------------------------------------------------------------|
| Bash           | `type -P`                                                     |
| Zsh            | `whence -p` or `$commands`                                    |
| Fish           | `type -q` with external-command verification where needed     |
| PowerShell 7+  | `Get-Command -CommandType Application`                        |
| Nushell        | `which`, filtering for external commands                      |

A general command lookup may resolve an alias, function, or built-in instead of an external executable.

The discovery method MUST match the integration's requirements.

### 7.2 Executable identity

A matching command name does not prove that the expected application is being executed.

Where executable identity matters, verify the resolved path and relevant application capabilities.

Account for:

- Platform-specific executable names and extensions
- `PATH` ordering
- User and system installation locations
- WSL interoperability
- MSYS2 and Git Bash behavior
- Earlier modifications to the current session's `PATH`

Do not modify `PATH` to compensate for an incorrect or incomplete application installation.

### 7.3 Failure and performance

Missing executables SHOULD be skipped quietly during normal startup.

Diagnostics MAY expose the unavailable integration when explicitly requested.

Only inspect integrations that are enabled and applicable to the current shell and execution context.

Any caching MUST remain local to the shell implementation and MUST NOT create a cross-shell synchronization mechanism.

## 8. Version and Capability Detection

### 8.1 Detection policy

Check application versions only when required behavior depends on them.

Prefer capability detection over version comparisons when the application provides a reliable mechanism.

Version detection MUST:

- Use documented application interfaces
- Handle unexpected or malformed output
- Avoid unnecessary subprocesses
- Avoid network access
- Avoid installation or updates
- Skip only the features that require unavailable capabilities

### 8.2 Compatibility classification

| Classification     | Meaning                                                          |
|--------------------|-------------------------------------------------------------------|
| Supported          | Implemented and validated for the declared environment.          |
| Partially supported| Some features or environments remain incomplete.                 |
| Unsupported        | Unavailable or explicitly out of scope.                          |

Pending validation is a tracking state, not a compatibility classification.

Evaluate compatibility for each shell, platform, execution environment, feature, and application version.

## 9. Execution Context

### 9.1 Context requirements

| Feature                          | Applicable context                                                  |
|----------------------------------|----------------------------------------------------------------------|
| Required environment variables   | Contexts that need them                                             |
| Aliases and functions            | Interactive sessions unless explicitly required elsewhere            |
| Key bindings and fuzzy selection | Interactive sessions                                                |
| Completion                       | Interactive sessions where supported                                |
| Prompt integration               | Interactive sessions                                                |
| Application hooks                | Only contexts required by the application                           |

Non-interactive initialization MUST remain minimal and MUST NOT introduce prompts, banners, or unexpected output.

### 9.2 Login behavior

Login and interactive are separate properties.

An integration MUST document which startup files load it and whether login and non-login sessions require different behavior.

Repeated startup paths MUST NOT initialize the same integration more than once.

## 10. Shell-Specific Integration

### 10.1 Bash

Bash integrations MUST:

- Target Bash 4.4+
- Use Bash-native syntax and discovery
- Respect the interactive startup boundary
- Avoid unconditional external commands
- Respect `HETFS_CONFIG_PRECEDENCE`
- Provide integration-specific disable controls
- Avoid modifying user configuration or application files
- Isolate optional module failures

The current Bash startup sequence loads core modules, general utilities, optional application aliases, optional integrations, the fallback prompt, and finally the local override file.

Current optional integration order:

1. fzf
2. Zoxide
3. Starship

### 10.2 Zsh

Zsh integrations MUST:

- Use native Zsh syntax and startup behavior
- Respect the existing module loading order
- Avoid Bash-specific initialization scripts
- Avoid repeated completion setup and hooks
- Respect `HETFS_CONFIG_PRECEDENCE` where definitions are managed
- Provide integration-specific disable controls
- Avoid modifying user configuration or application files

The current Zsh startup sequence loads required core modules, optional application modules and integrations, and the fallback prompt last.

Current optional integration order:

1. Application aliases and utilities
2. Starship
3. Zoxide
4. Plugins
5. fzf

Zsh currently has no equivalent HETFS-managed local override stage after its modules. Do not claim Bash and Zsh override parity until a native Zsh mechanism is explicitly designed, implemented, and validated.

### 10.3 Fish

Fish integrations MUST use native functions, abbreviations, completions, events, and variable scopes.

They MUST respect `status is-interactive`, avoid duplicate event handlers, and preserve Fish-specific environment and completion behavior.

Fish integration implementation remains part of the planned development sequence.

### 10.4 PowerShell 7+

PowerShell integrations MUST use native PowerShell APIs, preserve object-pipeline behavior, avoid stray output, and respect profile execution contexts.

PowerShell profile lifecycle, deployment, and configuration management belong to [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile).

Shell Config owns only explicitly approved shell-side integration behavior. It MUST NOT duplicate profile lifecycle or deployment responsibilities.

### 10.5 Nushell

Nushell integrations MUST use native commands, structured data, environment scoping, and completion mechanisms.

They MUST NOT assume POSIX behavior or alter pipeline semantics.

Nushell resolves `source` paths at parse time. Optional generated files therefore require a design that handles missing files safely without creating startup dependencies.

Nushell integration implementation remains part of the planned development sequence.

## 11. Integration Categories

| Category              | Examples                            |
|-----------------------|-------------------------------------|
| Command-line utilities| `bat`, `eza`, `fd`, `ripgrep`       |
| Navigation            | `zoxide`                            |
| Interactive selection | `fzf`                               |
| Project environments  | `direnv`                            |
| Prompt                | `starship`                          |
| File management       | `yazi`                              |

These are examples, not approved or required dependencies.

Each application requires an explicit integration contract before implementation.

## 12. Configuration Ownership

### 12.1 Ownership boundaries

Application configuration remains owned by the application or the user.

Examples include:

- Themes and color schemes
- Key bindings and application shortcuts
- Plugins and extensions
- Application configuration files
- Application-specific state and databases
- Native completion definitions

Shell Config MUST NOT deploy competing copies, overwrite application configuration, or silently create application-owned files.

### 12.2 Environment variables

Set application variables only when the shell integration requires them.

Preserve existing user values unless a documented and approved rule establishes otherwise.

Any variable introduced by an integration MUST have a documented purpose, scope, default, and ownership rule.

### 12.3 Configuration paths

Use documented application configuration discovery.

A custom configuration path requires:

- A documented reason
- An explicit owner
- An opt-out mechanism
- Preservation of existing settings
- Documentation of effects on other processes

## 13. Functions, Aliases, and Wrappers

### 13.1 Definition precedence

Shell Config uses the following policy for HETFS-managed aliases and functions:

| `HETFS_CONFIG_PRECEDENCE` | Behavior                                                                 |
|---------------------------|--------------------------------------------------------------------------|
| `user`                    | Default. Preserve existing user aliases and functions.                   |
| `hetfs`                   | HETFS definitions take precedence over conflicting definitions.           |

Set the variable before shell modules load.

Invalid values MUST produce a diagnostic and fall back to `user`.

Each shell implements this policy natively. A shared alias registry or cross-shell synchronization layer is not permitted.

An installed executable does not automatically prevent an HETFS alias or function from being defined.

This policy applies to aliases and functions. It does not authorize modifications to application configuration, unrelated environment variables, or unmanaged files.

See the [Configuration Contract](./configuration-contract.md).

### 13.2 Aliases

Use aliases for simple command substitutions.

Aliases MUST NOT introduce complex argument processing, hidden side effects, or behavior that requires function-level control.

### 13.3 Functions

Use functions when behavior requires:

- Argument validation
- Conditional execution
- Multiple commands
- Error handling
- Shell-specific behavior
- Explicit confirmation
- Exit-status preservation

Functions SHOULD avoid unnecessary global state and document their side effects.

### 13.4 Wrappers

Wrappers MUST:

- Forward arguments correctly
- Preserve standard input, output, and error streams
- Preserve meaningful exit statuses
- Handle missing executables
- Avoid reporting failure as success
- Document intentional differences from the original executable

Native commands MUST NOT be overridden without a documented purpose, behavior, portability constraints, and tests.

### 13.5 Local overrides

Where a shell supports a local user configuration stage, load it after HETFS modules.

Document its path, discovery, loading order, failure behavior, and ownership.

Do not claim equivalent override behavior across shells unless the implementation and tests establish it.

## 14. Completion Integration

Completion integrations MUST:

1. Use native shell mechanisms.
2. Use documented application interfaces.
3. Declare supported shells and platforms.
4. Avoid duplicate registration.
5. Respect existing completion configuration.
6. Avoid unnecessary startup work.
7. Be tested independently from command initialization.

A completion failure MUST NOT prevent the underlying application from working.

## 15. Prompt Integration

Prompt integrations MUST initialize only in applicable interactive sessions.

They MUST:

- Verify the executable and required capabilities
- Use documented initialization hooks
- Define prompt-provider selection
- Avoid competing prompt providers without an explicit policy
- Preserve user-selected prompt behavior
- Keep a usable fallback prompt
- Avoid unnecessary prompt refresh work
- Leave themes and application settings to their owner

The fallback prompt MUST NOT overwrite a prompt that the user has explicitly chosen to preserve.

## 16. Disable Controls

Every optional integration MUST provide a documented and tested disable control.

Controls MUST be checked before initialization and MUST affect only their intended integration.

Example naming convention:

```sh
HETFS_BASH_DISABLE_FZF=1
HETFS_ZSH_DISABLE_FZF=1
```

These names illustrate the convention. Actual controls MUST be documented by each integration.

A shell-wide disable control MUST be documented separately and MUST NOT modify user configuration.

## 17. Initialization and Idempotency

### 17.1 Initialization requirements

Initialize only after checking:

1. Applicable execution context
2. Integration enablement
3. Executable availability
4. Required capabilities
5. Existing initialization state

For generated shell code:

- Verify the executable.
- Use its documented initialization command.
- Capture generated output.
- Reject empty or invalid output.
- Validate syntax before evaluation where practical.
- Evaluate only code generated by the verified executable through its documented interface.
- Never evaluate untrusted or network-provided content.

### 17.2 Initialization state

Record successful initialization only after the integration completes successfully.

An existing user definition intentionally preserved under the precedence policy MAY be recorded as a resolved state, but it MUST NOT be misreported as native integration initialization.

### 17.3 Repeated initialization

Repeated initialization MUST NOT duplicate:

- Hooks
- Completion registrations
- Key bindings
- Function definitions
- Prompt configuration
- Environment mutations
- Wrapper behavior

Integration state MUST remain native to the target shell and MUST NOT create a shared cross-shell registry.

## 18. Failure Handling

Integrations MUST treat failure as an expected condition.

### 18.1 Failure categories

| Category                | Expected handling                                                      |
|-------------------------|-------------------------------------------------------------------------|
| Missing executable      | Skip silently during normal startup                                    |
| Incompatible version    | Skip incompatible features; report only when explicitly requested      |
| Missing capability      | Skip only features that depend on the capability                       |
| Invalid generated output| Reject output and report the failure                                   |
| Runtime initialization failure| Report without disrupting unrelated configuration                |
| Completion failure      | Isolate from command initialization                                    |
| Prompt failure          | Fall back to the native fallback prompt                                |

### 18.2 Isolation

A failure in one integration MUST NOT:

- Prevent unrelated integrations from loading
- Prevent core shell configuration from loading
- Change global shell behavior unintentionally
- Terminate the shell session
- Leave misleading success state
- Trigger installation, updates, or network access

### 18.3 Reporting

Startup diagnostics SHOULD remain quiet by default.

Detailed diagnostics MUST be available through an explicit diagnostic mechanism.

Diagnostics MUST NOT expose secret values, credentials, or sensitive paths.

## 19. Performance Requirements

Integrations SHOULD minimize:

- External process creation
- Repeated executable discovery
- Redundant version checks
- Unnecessary filesystem operations
- Parsing of large generated output
- Repeated sourcing of the same integration
- Work performed in non-interactive sessions

Initialization SHOULD remain proportional to the number of enabled integrations and their declared capabilities.

Performance MUST be measured using the native shell runtime in the target execution context.

## 20. Security Requirements

Integrations MUST:

- Never execute untrusted or unverified code
- Never evaluate network-provided content
- Never install or update applications during startup
- Never require elevated privileges
- Never expose credentials, tokens, or private keys
- Validate executable identity where required
- Prefer structured output over unvalidated string parsing
- Avoid unsafe command construction
- Respect filesystem permissions
- Avoid writing to application-owned files
- Avoid modifying persistent system configuration

Generated shell code MUST come only from a verified executable invoked through its documented interface.

## 21. Platform Compatibility

Each integration MUST document its supported platforms independently.

Support on one platform does not imply support on another.

WSL, MSYS2, and Git Bash MUST be validated separately from native Linux, macOS, and native Windows.

Platform-specific behavior, path handling, and executable discovery differences MUST be documented for each integration.

## 22. Testing and Validation

### 22.1 Required test coverage

Tests SHOULD cover:

- Executable discovery
- Capability detection
- Version handling
- Initialization behavior
- Repeated initialization
- Enablement and disable controls
- Failure isolation
- Completion and prompt behavior
- Precedence behavior
- Environment preservation
- Exit-status preservation
- Interaction with unrelated integrations

### 22.2 Validation evidence

Validation records SHOULD identify:

- Shell and version
- Operating system and execution environment
- Startup context
- Integration and application version
- Command executed
- Exit status
- Result summary
- Skipped tests
- Known limitations

A test is passing only when it has actually run and produced a recorded successful result.

Static syntax checks alone do not establish runtime correctness.

## 23. Diagnostics

Shell Config SHOULD provide a way to inspect integration status, including:

- Applicable integrations for the current shell
- Enabled and disabled integrations
- Available executables
- Detected versions and capabilities
- Initialization state
- Failures and reasons

Diagnostics MUST NOT expose secrets, credentials, or sensitive paths.

Diagnostics MUST remain opt-in and MUST NOT perform installation, updates, or network access.

## 24. Architectural Constraints

1. Integrations are optional unless explicitly approved otherwise.
2. Each shell owns its native integration implementation.
3. No cross-shell runtime, alias registry, or synchronization layer is permitted.
4. Core configuration remains independent of optional integrations.
5. Startup performs no installation, update, or network operation.
6. Application configuration remains owned by the application or the user.
7. User aliases and functions are preserved by default.
8. `HETFS_CONFIG_PRECEDENCE` is implemented natively.
9. Disable controls exist for every optional integration.
10. Failures are isolated from unrelated integrations and core configuration.
11. Initialization state reflects successful initialization only.
12. Generated code is evaluated only from verified executables through documented interfaces.
13. PowerShell profile lifecycle remains owned by HETFS PowerShell Profile.
14. Compatibility claims require recorded validation evidence.

## 25. Acceptance Criteria

- [ ] Integration architecture and lifecycle are defined
- [ ] Required documentation per integration is specified
- [ ] Executable discovery is documented for all supported shells
- [ ] Capability detection is required over version assumptions
- [ ] Execution contexts are defined for interactive and non-interactive use
- [ ] Shell-specific integration behavior is documented
- [ ] Configuration ownership boundaries are explicit
- [ ] Alias, function, and wrapper rules are documented
- [ ] Completion and prompt integration requirements are defined
- [ ] Disable controls are required for every optional integration
- [ ] Initialization and idempotency requirements are explicit
- [ ] Failure handling isolates optional integrations
- [ ] Performance and security requirements are testable
- [ ] Platform compatibility is validated per environment
- [ ] Diagnostics are available without exposing secrets

## 26. References

- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell Documentation](https://learn.microsoft.com/powershell/)
- [Nushell Documentation](https://www.nushell.sh/book/)
- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-support.md)
- [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile)

---

<div align="center">HETFS LTD. — Code for a Brighter Future.</div>
