# Environment Management

Predictable initialization. Native path handling. Safe propagation.

| Field        | Value                |
|--------------|----------------------|
| Project      | HETFS Shell Config   |
| Status       | Proposed             |
| Version      | 1.3                  |
| Last updated | 2026-12-24           |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Scope](#2-scope)
3. [Design Principles](#3-design-principles)
4. [Environment Management Boundaries](#4-environment-management-boundaries)
5. [Environment Variables](#5-environment-variables)
6. [Variable Naming and Conventions](#6-variable-naming-and-conventions)
7. [Variable Precedence](#7-variable-precedence)
8. [PATH Management](#8-path-management)
9. [Platform and Runtime Detection](#9-platform-and-runtime-detection)
10. [XDG Base Directory Support](#10-xdg-base-directory-support)
11. [Shell-Specific Environment Behavior](#11-shell-specific-environment-behavior)
12. [Startup Lifecycle Integration](#12-startup-lifecycle-integration)
13. [Environment Propagation](#13-environment-propagation)
14. [External Tool Integration](#14-external-tool-integration)
15. [Security Requirements](#15-security-requirements)
16. [Performance Requirements](#16-performance-requirements)
17. [Diagnostics and Validation](#17-diagnostics-and-validation)
18. [Architectural Constraints](#18-architectural-constraints)
19. [Decisions Required Before Implementation](#19-decisions-required-before-implementation)
20. [Acceptance Criteria](#20-acceptance-criteria)
21. [References](#21-references)

---

## 1. Purpose

This document defines how HETFS Shell Config manages environment variables, executable search paths, platform detection, and environment propagation across Bash, Zsh, Fish, PowerShell 7+, and Nushell.

Requirements are shared, but implementations MUST use native shell mechanisms. Identical file structures, variable representations, or initialization sequences are not required.

It aligns with the [Configuration Contract](./configuration-contract.md), [Startup Lifecycle](./startup-lifecycle.md), and [Shell and Platform Support](./shell-support.md).

These are architectural requirements, not a claim that every feature is implemented or validated.

## 2. Scope

**In scope:**

- Environment variable initialization and preservation
- Session-level `PATH` management
- Platform and runtime detection
- Variable precedence and explicit overrides
- Environment propagation to child processes
- Native shell-specific environment behavior
- Optional tool environment integration
- Security, performance, diagnostics, and validation

**Out of scope:**

- Operating system installation and provisioning
- System-wide environment management
- Package managers and application installation
- Application configuration beyond shell-side integration
- Secret management
- Dotfile deployment
- Terminal emulator configuration
- Persistent environment changes outside an explicitly approved setup or deployment process

## 3. Design Principles

| Principle        | Requirement                                                                                                              |
|------------------|--------------------------------------------------------------------------------------------------------------------------|
| Native           | Use each shell's own variable and path mechanisms.                                                                       |
| Preserving       | Keep inherited values unless an explicit policy authorizes an override.                                                   |
| Predictable      | Variable precedence MUST NOT depend on accidental module load order.                                                      |
| Idempotent       | Repeated initialization MUST NOT add duplicate managed `PATH` entries.                                                    |
| Minimal          | Change only environment values required by Shell Config's responsibilities.                                                |
| Platform-aware   | Account for Linux, macOS, Windows, WSL, MSYS2, and Git Bash.                                                               |
| Context-aware    | Respect login, interactive, and non-interactive execution.                                                                 |
| Failure-tolerant | Missing optional directories or tools MUST NOT prevent startup.                                                            |
| Secure           | Do not introduce unsafe paths, expose secrets, or modify privileged environments unexpectedly.                              |

Environment initialization MUST NOT install or download software, create directories, change persistent system settings, require administrative privileges, access the network, or perform unnecessary external operations.

## 4. Environment Management Boundaries

Environment management is limited to the current shell process and the environment inherited by its child processes.

### 4.1 Responsibilities

Shell Config MAY:

- Define documented session variables
- Configure approved user-level executable search paths
- Detect shell, platform, runtime, and available capabilities
- Set environment values required by optional shell integrations
- Preserve inherited values and apply documented defaults
- Provide diagnostics for environment configuration
- Normalize behavior where practical without hiding native differences

### 4.2 External boundaries

Shell Config MUST NOT independently manage environment configuration owned by an application, operating system, or provisioning workflow.

Initializing a tool's shell integration does not transfer ownership of that tool's environment configuration.

Shell Config MUST NOT modify persistent system or user environment settings during startup.

### 4.3 PowerShell 7+

PowerShell environment handling MUST use native PowerShell 7+ mechanisms.

Profile lifecycle, deployment, and configuration management belong to [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile).

Shell Config MAY provide approved session-level integration through an agreed cross-project contract. It MUST NOT establish a competing profile lifecycle or modify profile deployment.

Windows PowerShell 5.1 is outside the project scope.

## 5. Environment Variables

Environment variables provide configuration and state to the current process and, when exported, its child processes.

### 5.1 Variable categories

| Category            | Guidance                                                                                       |
|---------------------|------------------------------------------------------------------------------------------------|
| Shell-local         | Keep internal implementation state local when child processes do not need it.                  |
| Exported            | Export only values required by child processes.                                                |
| Runtime and platform| Treat values supplied by the operating system or execution environment as external state.       |
| Application-specific| Set only for an optional integration, following the application's documented interface.         |
| HETFS-specific      | Use documented `HETFS_` names and explicit behavior.                                            |

Common environment variables include:

- `HOME`
- `USER`
- `SHELL`
- `PATH`
- `PWD`
- `TMPDIR`
- `TEMP`
- `TMP`
- `XDG_CONFIG_HOME`
- `XDG_DATA_HOME`
- `XDG_STATE_HOME`
- `XDG_CACHE_HOME`
- `XDG_RUNTIME_DIR`

Availability, casing, representation, and meaning vary across platforms and shells. Implementations MUST NOT assume that every variable exists.

### 5.2 Native representations

Environment representations differ:

- **Bash and Zsh** distinguish shell parameters from exported environment variables.
- **Fish** uses native variable scopes and list values.
- **PowerShell** exposes process environment values through the `Env:` provider.
- **Nushell** uses its native environment model and structured values.

Implementations MUST preserve these distinctions.

### 5.3 Application variables

Application-specific variables MUST be set only when the relevant integration requires them.

Existing user values MUST be preserved unless a documented integration policy explicitly provides an override.

Shell Config MUST NOT redefine application behavior or take ownership of application-specific configuration.

## 6. Variable Naming and Conventions

### 6.1 Naming

- Use established environment variable names where applicable.
- Prefix project-specific variables with `HETFS_`.
- Document non-obvious behavior and accepted values.
- Avoid creating competing names for existing standards.
- Preserve platform-specific casing.

### 6.2 Case sensitivity

Windows environment variable names are case-insensitive. Unix-like systems generally treat them as case-sensitive.

On Windows, `PATH` and `Path` MUST be treated as the same environment variable.

Implementations MUST use native comparison and assignment behavior for the target platform.

### 6.3 Reserved variables

The following variables MUST NOT be changed without a documented technical reason and tests:

- `HOME`
- `PWD`
- `OLDPWD`
- `SHELL`
- `USER`
- `PATH`

Approved `PATH` additions are governed by [Section 8](#8-path-management).

## 7. Variable Precedence

### 7.1 Precedence model

When assigning defaults, use this precedence from highest to lowest:

1. Command-specific or process-level overrides
2. Existing user-defined or inherited environment values
3. Shell Config defaults
4. Platform-specific fallback behavior when no value exists

This is a policy model, not a universal shell execution order. Each implementation MUST respect native environment inheritance and startup behavior.

### 7.2 Existing and empty values

A default MUST be assigned only when a variable is unset or when its documented semantics explicitly treat an empty value as unset.

An explicitly empty value MUST otherwise be preserved.

XDG variables have their own specification-defined rules, which take precedence over generic empty-value preservation.

### 7.3 Overrides and conflicts

User-defined values MUST take precedence over Shell Config defaults.

An override MUST have:

- A documented variable or configuration mechanism
- Defined accepted values
- Explicit precedence
- Defined behavior for invalid values
- Native implementation
- Runtime tests

Incompatible definitions MUST NOT be resolved accidentally through module load order.

### 7.4 Ordering

Environment values MUST be initialized before dependent integrations.

Later initialization stages MUST NOT silently redefine existing values.

### 7.5 Configuration ownership precedence

The `HETFS_CONFIG_PRECEDENCE` setting governs conflicting aliases and functions, not general environment variable precedence.

| Value      | Behavior                                                        |
|------------|-----------------------------------------------------------------|
| `user`     | Preserve existing user aliases and functions.                   |
| `hetfs`    | Give HETFS definitions precedence.                              |
| Unset      | Use `user`.                                                     |
| Invalid    | Fall back to `user` and issue a diagnostic.                     |

Each shell implements this policy natively. It MUST NOT introduce a shared alias registry or cross-shell synchronization mechanism.

## 8. PATH Management

`PATH` determines which executable is selected when a command is invoked. Changes MUST be deterministic, safe, and idempotent.

### 8.1 Ownership and limits

Shell Config MAY add approved user-level executable directories to the current session.

It MUST NOT:

- Install executables
- Modify package-manager or system-wide state
- Remove unrelated user entries
- Replace the inherited `PATH` without an explicit policy
- Assume fixed installation prefixes
- Create missing directories
- Add unapproved or untrusted directories
- Change persistent environment settings during startup

### 8.2 Construction

Implementations MUST:

- Read the inherited path using the shell's native representation
- Identify explicitly approved directories
- Verify that candidate directories exist
- Compare entries using platform-appropriate rules
- Add missing entries in a documented order
- Preserve unrelated entries and their relative ordering
- Avoid repeated additions

Native arrays or lists SHOULD be preferred over fragile string manipulation.

### 8.3 Duplicate handling

Unix-like path comparisons SHOULD respect case.

Windows path comparisons MUST account for case-insensitive filesystem behavior.

Comparison MUST use literal path values, not shell pattern matching.

Similar-looking directory names MUST NOT be treated as equivalent.

Normalization for comparison MUST NOT silently rewrite inherited entries.

### 8.4 Ordering

Every implementation MUST document the ordering of managed entries.

Inherited entry order MUST remain unchanged unless an explicit policy authorizes a different order.

Prepending a directory changes command resolution priority and MUST have a documented reason.

### 8.5 Missing, empty, and relative entries

Missing optional directories MUST be skipped.

Shell Config MUST NOT add empty or relative entries.

On POSIX systems, an empty `PATH` entry represents the current working directory. Implementations MUST NOT introduce this condition.

Existing inherited empty entries MUST NOT be silently rewritten. Diagnostics SHOULD identify them as a potential security risk.

### 8.6 Native representations

| Shell          | Representation                                                          |
|----------------|-------------------------------------------------------------------------|
| Bash           | Colon-delimited string; arrays MAY be used for safe manipulation        |
| Zsh            | Native `path` array tied to `PATH`                                      |
| Fish           | Exported list variable                                                  |
| PowerShell 7+  | String with a platform-dependent separator                              |
| Nushell        | Native list                                                             |

A shared implementation MUST NOT obscure these differences.

### 8.7 Current implementation considerations

The current Bash implementation manages user binary directories and detected Homebrew paths through its native path module.

The current Zsh environment bootstrap adds `~/.local/bin` when that directory exists and is not already present.

These implementations have different startup contexts. Bash currently performs this work through interactive configuration, while Zsh performs its environment bootstrap through `.zshenv`.

These behaviors MUST be validated and documented independently. They do not establish identical environment behavior across shells.

### 8.8 Validation

Tests MUST verify:

- Preservation of inherited entries
- Approved directory additions
- Duplicate prevention
- Deterministic ordering
- Missing directory handling
- Repeated initialization
- Platform-specific comparison behavior
- Native representation
- Command resolution after additions
- Behavior with empty and relative inherited entries

## 9. Platform and Runtime Detection

### 9.1 Target platforms

Linux, macOS, and Windows are intended targets.

An intended target MUST NOT be described as validated support without the evidence required by [Shell and Platform Support](./shell-support.md).

### 9.2 Detection requirements

Use reliable native information to distinguish:

- Operating system
- Shell and version
- Architecture
- Execution environment
- Available runtime capabilities
- Relevant filesystem and path behavior

The shell name alone MUST NOT be used to infer the operating system.

Prefer capability checks over broad platform assumptions.

Detection MUST remain lightweight and MUST NOT invoke installers, package managers, or network services.

### 9.3 Execution environments

| Environment | Considerations                                                                                                    |
|-------------|-------------------------------------------------------------------------------------------------------------------|
| Linux       | Distribution differences, XDG conventions, filesystem layout, and executable locations.                           |
| macOS       | Shell versions, architecture, system tools, login sessions, and executable locations.                             |
| Native Windows | Native paths, case-insensitive environment variables, executable extensions, and user/system environment boundaries. |
| WSL         | Linux execution within Windows. Linux and Windows paths are not interchangeable.                                  |
| MSYS2       | Unix-like runtime with its own filesystem and path conventions.                                                   |
| Git Bash    | Bash supplied by Git for Windows, with its own executable and path resolution behavior.                           |

WSL, MSYS2, and Git Bash MUST be validated separately.

Results from one environment MUST NOT be treated as evidence for another.

## 10. XDG Base Directory Support

On supported Unix-like systems, Shell Config SHOULD follow the [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/).

### 10.1 Standard variables

| Variable           | Purpose                  | Default            |
|--------------------|--------------------------|--------------------|
| `XDG_CONFIG_HOME`  | User configuration files | `$HOME/.config`    |
| `XDG_DATA_HOME`    | User data files          | `$HOME/.local/share` |
| `XDG_STATE_HOME`   | User state files         | `$HOME/.local/state` |
| `XDG_CACHE_HOME`   | User cache files         | `$HOME/.cache`     |
| `XDG_RUNTIME_DIR`  | User runtime files       | No standard default|

### 10.2 Validation and defaults

For the four base directory variables:

- An unset or empty value MUST use the specified default when `HOME` is available.
- A relative value MUST be treated as invalid and the specified default used.
- An absolute user-defined value MUST be preserved.

Implementations MUST NOT create the target directories during ordinary startup.

`XDG_RUNTIME_DIR` has separate requirements. It MUST NOT be assigned an invented default. Its permissions, ownership, and lifecycle are governed by the specification and platform environment.

### 10.3 Existing values

Valid existing XDG values MUST be preserved.

Implementations MUST NOT assume that `~/.config` is the active configuration directory.

Invalid values MUST be handled according to the specification without modifying unrelated environment variables.

### 10.4 Scope

XDG support defines environment locations. It does not authorize creating application directories, state files, or cache directories during startup.

Directory creation belongs to an application or an explicitly approved provisioning step.

### 10.5 Implementation consistency

The current Zsh bootstrap rejects relative XDG base directory values and falls back to defaults.

The current Bash environment module supplies defaults for unset or empty values but does not currently validate relative values.

The Bash implementation therefore requires further alignment with the XDG specification before it can claim full compliance.

This distinction MUST remain visible in implementation reviews and validation results.

## 11. Shell-Specific Environment Behavior

Every implementation MUST use valid native syntax and follow the [Startup Lifecycle](./startup-lifecycle.md).

### 11.1 Bash

- Distinguish shell-local variables from exported variables.
- Export only values needed by child processes.
- Use native arrays or safe path handling where appropriate.
- Respect login, interactive, and non-interactive startup behavior.
- Do not assume `.bashrc` always loads.
- Account for `BASH_ENV` in non-interactive execution.
- Keep environment initialization independent of optional integrations.

The current implementation loads its environment and path modules from interactive `.bashrc`. It does not currently provide a separate login environment entry point.

### 11.2 Zsh

- Use native parameters and the tied `path` array.
- Respect `.zshenv`, `.zprofile`, and `.zshrc` boundaries.
- Keep `.zshenv` minimal because it runs for scripts and non-interactive invocations.
- Do not initialize interactive integrations in `.zshenv`.
- Preserve explicitly configured `ZDOTDIR` and valid XDG values.

The current `.zshenv` initializes XDG defaults and adds an existing `~/.local/bin` directory to `PATH` without creating directories.

### 11.3 Fish

Fish implementation is planned.

It MUST use native variable scopes and list-based `PATH` handling.

Universal variables MUST NOT be used for transient process environment state.

Because `config.fish` can load in non-interactive shells, interactive behavior MUST be guarded using native context checks.

### 11.4 PowerShell 7+

PowerShell implementation is planned.

It MUST use native `$env:` access and account for platform-specific path separators and environment variable casing.

Profile code MUST remain safe in non-interactive execution contexts because profiles can load without an interactive terminal unless disabled with `-NoProfile`.

Windows PowerShell 5.1 is excluded.

### 11.5 Nushell

Nushell implementation is planned.

It MUST use the native `$env` record and list operations for `PATH`.

It MUST preserve structured values and follow Nushell's native environment and startup behavior.

POSIX shell semantics MUST NOT be assumed.

## 12. Startup Lifecycle Integration

### 12.1 Initialization dependencies

Where the shell supports distinct stages, environment management SHOULD precede integrations that depend on it.

The logical dependency sequence is:

1. Detect shell and runtime context
2. Identify operating system and execution environment
3. Initialize approved environment variables
4. Configure approved `PATH` entries
5. Evaluate required capabilities
6. Initialize dependent integrations
7. Continue with interactive configuration where applicable

This is a dependency model, not a requirement for identical file ordering.

### 12.2 Execution contexts

| Context       | Requirement                                                                                                           |
|---------------|------------------------------------------------------------------------------------------------------------------------|
| Login         | Preserve values supplied by the operating system, login manager, or parent process.                                    |
| Interactive   | Apply approved session defaults and interactive integrations idempotently.                                             |
| Non-interactive | Initialize only values required by commands and scripts. Avoid prompts and terminal-dependent behavior.                |
| Remote        | Do not assume local startup files, terminal availability, or inherited user configuration.                             |

### 12.3 Repetition and failure

Initialization MUST NOT assume it runs exactly once unless the native lifecycle guarantees that behavior.

Repeated initialization MUST NOT create duplicate path entries or unintended state.

Missing optional components MUST NOT prevent startup.

Diagnostics SHOULD be actionable, contain no secrets, and avoid disrupting non-interactive execution.

## 13. Environment Propagation

Environment changes affect the current process and the child processes it starts.

Implementations MUST:

- Export only values required by child processes
- Keep internal implementation variables local where possible
- Scope temporary overrides to the intended command
- Avoid unnecessary changes before executing external commands
- Preserve automation-provided environment values
- Avoid assuming local environment variables automatically reach remote sessions
- Document values required by integrations and their propagation behavior

Credentials, temporary directories, runtime variables, and other automation-provided values MUST NOT be replaced without a documented requirement.

## 14. External Tool Integration

Availability, shell initialization, application configuration, installation, and updates are separate responsibilities.

Shell Config owns only the approved shell-side integration.

### 14.1 Availability

Use native executable discovery before invoking an external tool.

Discovery MUST account for aliases, functions, built-ins, and executable resolution where relevant.

Missing tools MUST be handled safely.

### 14.2 Environment variables

Set tool-specific environment variables only when the integration requires them.

Existing user values MUST be preserved unless a documented override explicitly applies.

### 14.3 Installation and configuration boundaries

Startup MUST NOT:

- Install or update tools
- Invoke package-manager recovery
- Download dependencies
- Modify external application installations
- Replace application configuration
- Perform network-based discovery

Integration initialization MUST remain independent of application installation and maintenance.

## 15. Security Requirements

Environment configuration can affect command resolution, application behavior, and process execution. It MUST be treated as security-sensitive.

Implementations MUST:

- Never embed credentials, tokens, or private keys
- Never print sensitive environment values
- Validate path inputs before using them
- Avoid unsafe path construction and command evaluation
- Avoid privilege escalation
- Avoid persistent system configuration changes
- Preserve inherited security-related values unless an explicit policy authorizes a change
- Avoid introducing untrusted directories into privileged execution environments

### 15.1 PATH security

`PATH` controls executable resolution.

Shell Config MUST NOT introduce untrusted or inappropriate user-writable directories into privileged environments.

It MUST NOT assume that a user's interactive `PATH` is safe for elevated execution.

Existing suspicious entries SHOULD be reported through diagnostics without being silently rewritten.

### 15.2 Secret management

Secret storage, retrieval, rotation, and injection are outside the scope of this document.

Any future secret-management integration requires a separate security design.

## 16. Performance Requirements

Environment initialization SHOULD avoid:

- Repeated executable discovery
- Unnecessary subprocesses
- Package-manager queries
- Recursive filesystem scans
- Network access
- Repeated parsing and environment detection
- Redundant work across startup stages
- Expensive path normalization

Cache only state that remains valid for the lifetime and context in which it is used.

Measure each shell and relevant execution context separately.

## 17. Diagnostics and Validation

### 17.1 Diagnostics

Shell Config SHOULD provide a way to inspect:

- Shell and version
- Operating system and architecture
- Execution environment
- Startup context
- `PATH` entry count
- Missing or duplicate managed entries
- Available optional tools
- Presence of expected environment variables
- Relevant capabilities

Diagnostics MUST NOT print secret values or unnecessarily expose sensitive paths.

### 17.2 Static validation

CI SHOULD validate syntax using native tools verified against each shell's minimum version.

| Shell          | Validation              |
|----------------|-------------------------|
| Bash           | `bash -n`               |
| Zsh            | `zsh -n`                |
| Fish           | `fish --no-execute`     |
| PowerShell 7+  | PowerShell parser       |
| Nushell        | Nushell parser          |

Static validation does not establish runtime correctness.

### 17.3 Behavioral validation

Tests SHOULD cover:

- Variable precedence and preservation
- Export and child-process propagation
- `PATH` additions and ordering
- Duplicate prevention
- Missing and relative directories
- Platform and runtime detection
- XDG defaults and invalid values
- Repeated initialization
- Login, interactive, and non-interactive contexts
- Missing optional integrations
- Exit status preservation
- Security-sensitive path handling

### 17.4 Platform validation and evidence

Validate Linux, macOS, and Windows environments independently.

Treat native Windows, WSL, MSYS2, and Git Bash as separate targets.

Parsing alone does not verify a shell and platform combination.

Record the operating system, shell and version, environment, startup context, commands, test results, limitations, skips, and date.

Classify compatibility according to [Shell and Platform Support](./shell-support.md).

A test is passing only when it has actually run and produced a recorded successful result.

## 18. Architectural Constraints

1. Each shell uses native environment mechanisms.
2. Existing environment values are preserved unless an explicit override applies.
3. `PATH` changes are deterministic, idempotent, and documented.
4. Platform detection distinguishes relevant execution environments.
5. Shell Config does not provision system-wide settings or install software.
6. Application integrations remain optional unless explicitly approved otherwise.
7. Environment propagation is predictable and documented.
8. Configuration contains no secrets, and diagnostics expose none.
9. Initialization remains lightweight and follows native startup behavior.
10. Non-interactive execution does not depend on interactive configuration.
11. Compatibility claims require recorded evidence.
12. PowerShell support targets version 7 or newer.
13. XDG behavior follows the applicable specification.
14. No shared cross-shell environment runtime is introduced.

## 19. Decisions Required Before Implementation

- [ ] Exact environment variables owned by Shell Config
- [ ] Approved user-level `PATH` directories for each shell and platform
- [ ] `PATH` ordering and missing-directory diagnostics
- [ ] Platform and capability detection strategy
- [ ] XDG behavior and validation across all implementations
- [ ] Environment initialization boundaries for login and non-interactive shells
- [ ] Diagnostics interface and output conventions
- [ ] Environment propagation requirements for optional integrations
- [ ] Minimum shell versions and validation environments
- [ ] Automated environment regression coverage

Record each decision before making it an implementation requirement.

## 20. Acceptance Criteria

- [ ] Environment responsibilities and ownership boundaries are explicit
- [ ] Native environment mechanisms are documented for all five shells
- [ ] Variable precedence and preservation are defined
- [ ] `PATH` behavior is deterministic, idempotent, and documented
- [ ] Platform detection distinguishes Windows, WSL, MSYS2, and Git Bash
- [ ] XDG behavior follows the specification
- [ ] Startup behavior respects login and interactive boundaries
- [ ] Environment propagation is documented
- [ ] Optional integrations remain independent
- [ ] Security and performance requirements are testable
- [ ] Validation covers declared targets
- [ ] Compatibility claims require recorded evidence
- [ ] Outstanding implementation decisions are tracked

## 21. References

- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell Environment Variables](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_environment_variables)
- [Nushell Environment](https://www.nushell.sh/book/environment.html)
- [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Configuration Contract](./configuration-contract.md)
- [Shell and Platform Support](./shell-support.md)

---

<div align="center">HETFS LTD. — Code for a Brighter Future.</div>
