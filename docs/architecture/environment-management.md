# Environment Management

**Predictable initialization. Native path handling. Safe propagation.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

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

Requirements are shared, but implementations MUST use native shell mechanisms. No shared implementation language or identical variable handling is required.

It aligns with the [Configuration Contract](./configuration-contract.md), [Startup Lifecycle](./startup-lifecycle.md), and [Shell and Platform Support](./shell-support.md).

These are requirements, not a claim that any feature is implemented.

## 2. Scope

**In scope:** variable initialization, `PATH` changes, platform and runtime detection, precedence, propagation, shell-specific behavior, optional tool integration, and validation and diagnostics, all according to startup context.

**Out of scope:** operating system installation, system-wide provisioning, package managers, application installation or updates, secret management, dotfile deployment, terminal emulators, and application configuration beyond shell-side integration.

## 3. Design Principles

| Principle | Requirement |
|---|---|
| Native | Use each shell's own variable and path mechanisms, with no generic abstraction over them. |
| Preserving | Keep inherited values unless a documented policy authorizes an override. |
| Predictable | Precedence MUST NOT depend on accidental module or file load order. |
| Idempotent | Repeated initialization adds no duplicate `PATH` entries. |
| Minimal | Change only what Shell Config's responsibilities require. |
| Platform-aware | Account for Linux, macOS, Windows, WSL, MSYS2, and Git Bash differences. |
| Context-aware | Distinguish login, interactive, and non-interactive use where the shell does. |
| Degrades gracefully | A missing optional executable or directory never prevents startup. |

Startup MUST NOT install or download anything, change persistent system settings, require administrative privileges, create directories, use the network, or run unnecessary external processes.

## 4. Environment Management Boundaries

Management is limited to the current session and what its child processes inherit.

### 4.1 Responsibilities

Shell Config MAY:

- Define session variables and configure search paths.
- Detect shell and platform capabilities.
- Set values required by optional integrations.
- Normalize behavior across shells where practical.
- Preserve inherited values and provide diagnostics.

### 4.2 External boundaries

It MUST NOT independently manage environment configuration belonging to an application, operating system, or provisioning workflow. Initializing an integration does not transfer ownership of that application.

### 4.3 PowerShell

PowerShell handling MUST use native PowerShell 7+ mechanisms on the versions and systems listed in [Shell and Platform Support](./shell-support.md). Profile integration MUST respect the boundary with [pwsh-config](https://github.com/hetfs/pwsh-config). This reference does not itself establish a cross-repository contract.

## 5. Environment Variables

| Type | Guidance |
|---|---|
| Shell-local | Use for internal state that child processes do not need. |
| Exported | Use only when a subprocess needs the value. |
| Runtime and platform | Treat as external state. |
| Application-specific | Set only for optional integrations, following the application's documented interface. |

Runtime variables include `HOME`, `USER`, `SHELL`, `PATH`, `PWD`, `TMPDIR`, `TEMP`, `TMP`, and the `XDG_*` variables. Availability, casing, and meaning vary, so none may be assumed to exist.

Representations also differ. PowerShell exposes the environment through the `Env:` provider, while Nushell uses its own structured model.

Application behavior MUST NOT be redefined without an explicit architectural reason.

## 6. Variable Naming and Conventions

### 6.1 Naming

- Use established names, and do not create competing aliases for them.
- Prefix HETFS-specific variables with `HETFS_`.
- Document non-obvious behavior.
- Preserve platform casing.

### 6.2 Case sensitivity

Windows variable names are case-insensitive, while Unix-like names are generally case-sensitive. On Windows, `PATH` and `Path` MUST be treated as one variable.

### 6.3 Reserved variables

`HOME`, `PWD`, `OLDPWD`, `SHELL`, `USER`, and `PATH` MUST NOT be changed without technical justification and tests. Documented and tested `PATH` additions under section 8 satisfy this.

## 7. Variable Precedence

### 7.1 Model

From highest to lowest:

1. Command-specific or process-level overrides.
2. Values already set by the user or inherited environment.
3. Shell Config defaults.
4. Platform or application fallback behavior when nothing is set.

This is policy, not a universal execution order. Native inheritance and startup behavior still apply.

### 7.2 Existing and empty values

Set a default only when a variable is unset, or when its documented semantics treat empty as unset. Otherwise, preserve an empty value.

### 7.3 Overrides and conflicts

User overrides MUST win over defaults and SHOULD use documented mechanisms. Incompatible definitions MUST be resolved by explicit precedence, never by which module loads last.

### 7.4 Ordering

Variables MUST be initialized before integrations that depend on them. Later stages MUST NOT redefine them without an explicit policy.

## 8. PATH Management

`PATH` determines which executables run, so changes MUST be safe, deterministic, and idempotent.

### 8.1 Limits

Shell Config MAY add approved user-level directories for the current session. It MUST NOT install executables, alter package-manager or system-wide state, remove unrelated entries, replace `PATH` without explicit policy, assume fixed locations, or create missing directories.

### 8.2 Construction

1. Read the inherited `PATH` in its native form.
2. Identify approved directories and check that they exist.
3. Normalize them for comparison only.
4. Add missing entries in the documented order.
5. Leave all other entries unchanged.

### 8.3 Duplicates

Windows comparisons ignore case. Unix-like comparisons SHOULD respect it. Directories MUST NOT be treated as equivalent because their names look alike.

### 8.4 Ordering

Document where added directories go. Inherited order MUST be preserved unless explicit policy says otherwise, and a higher-priority entry requires a clear intent.

### 8.5 Missing and empty entries

Skip missing optional directories, and report them through diagnostics when an integration expects them.

In POSIX shells, an empty entry means the current directory. Shell Config MUST NOT add empty or relative entries. It MUST NOT silently rewrite inherited ones, though diagnostics SHOULD flag them as a security risk.

### 8.6 Native representations

| Shell | Representation |
|---|---|
| Bash | Colon-delimited string; arrays MAY be used for safe manipulation. |
| Zsh | `path` array tied to `PATH`. |
| Fish | Exported list variable. |
| PowerShell 7+ | String with a platform-dependent separator. |
| Nushell | List. |

Prefer native lists or arrays over delimiter manipulation.

### 8.7 Tests

Verify preservation, addition, deduplication, deterministic order, missing directories, repeated initialization, platform comparison rules, and native representation.

## 9. Platform and Runtime Detection

### 9.1 Targets

Linux, macOS, and Windows are intended targets. None is verified support without the evidence required by [Shell and Platform Support](./shell-support.md).

### 9.2 Detection

Use reliable native information to distinguish operating system, shell and version, architecture, execution environment, and capabilities. The shell name alone does not identify the operating system.

Prefer capability checks over broad platform assumptions. Checks MUST be lightweight and never invoke installers or package managers.

### 9.3 Environments

| Environment | Considerations |
|---|---|
| Linux | Distributions, XDG conventions, filesystem and executable layouts. No assumed package manager. |
| macOS | System tools, architecture, application locations, login-session behavior. No assumed package manager. |
| Windows native | Native paths, name case, executable extensions, user and system variables, PowerShell 7+. |
| WSL | Linux on Windows. Windows and Linux paths are not interchangeable. |
| MSYS2 and Git Bash | Unix-like shells with their own path conversion and command resolution. |

WSL, MSYS2, and Git Bash MUST be validated separately and explicitly classified. Their presence does not imply support for every shell.

## 10. XDG Base Directory Support

On Unix-like systems, Shell Config SHOULD follow the [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/).

| Variable | Purpose |
|---|---|
| `XDG_CONFIG_HOME` | Configuration files |
| `XDG_DATA_HOME` | Data files |
| `XDG_STATE_HOME` | State files |
| `XDG_CACHE_HOME` | Cache files |
| `XDG_RUNTIME_DIR` | Runtime files |

### 10.1 Defaults

Unset or empty base directory variables fall back to the specification's defaults, and relative values are ignored. `XDG_RUNTIME_DIR` has no standard default.

Shell Config MUST NOT change these defaults without a documented requirement.

### 10.2 Existing values

Valid existing values MUST be preserved, and `~/.config` MUST NOT be assumed. Invalid values are handled by the specification's fallback rules, without altering unrelated user values.

### 10.3 Scope

XDG support is environment configuration only. Creating application directories or state files belongs to the application or an approved provisioning step, not startup.

## 11. Shell-Specific Environment Behavior

Each implementation MUST use valid native syntax and follow [Startup Lifecycle](./startup-lifecycle.md).

### 11.1 Bash

Distinguish shell variables from exported ones, using `export` only where needed. Choose startup files by login and interactive context, and do not assume `.bashrc` always loads. Non-interactive Bash may read the file named by `BASH_ENV`.

### 11.2 Zsh

Use the tied `path` array instead of Bash techniques. Respect the differences between `.zshenv`, login, and interactive files.

### 11.3 Fish

Use Fish's variable scopes and list-based `PATH`. Do not use universal variables for transient session state. `config.fish` is read by non-interactive shells too, so guard interactive code with `status is-interactive`.

### 11.4 PowerShell 7+

Access variables through `$env:` and account for platform path rules. Profiles can load during non-interactive runs unless `-NoProfile` is used, so profile code MUST be safe there. Windows PowerShell 5.1 is not a target.

### 11.5 Nushell

Use the `$env` record and native list operations for `PATH`. Follow Nushell's environment and configuration loading behavior.

## 12. Startup Lifecycle Integration

### 12.1 Ordering

Where the shell supports distinct stages, environment management SHOULD run before dependent integrations:

1. Detect shell and runtime context.
2. Identify operating system and environment.
3. Initialize approved variables.
4. Construct and check `PATH`.
5. Evaluate capabilities.
6. Initialize dependent integrations.
7. Continue with interactive configuration.

This describes dependencies, not identical file ordering across shells.

### 12.2 Session types

| Session | Requirement |
|---|---|
| Login | Preserve values from the system, login manager, or parent, and avoid initializing twice. |
| Interactive | May set values and integrations for command-line work, idempotently. |
| Non-interactive | No dependence on interactive setup, and no prompts or terminal-dependent behavior. |

### 12.3 Repetition and failure

Do not assume setup runs exactly once unless the lifecycle guarantees it. Missing optional components MUST NOT stop startup. Diagnostics SHOULD be actionable, contain no secrets, and not disrupt non-interactive execution.

## 13. Environment Propagation

- Export only what child processes need, and keep internal variables local.
- Do not alter the environment unnecessarily before running commands.
- Scope temporary overrides to the intended command.
- Do not assume local variables reach SSH or other remote sessions.
- Preserve automation-provided `PATH`, credentials, temporary directories, and runtime variables unless a documented integration requires a change.

## 14. External Tool Integration

Availability, initialization, configuration, installation, and updates are separate responsibilities. Shell Config handles only optional shell-side setup.

### 14.1 Availability

Use native discovery before invoking a tool, accounting for aliases, functions, and built-ins. Handle missing executables safely.

### 14.2 Variables

Set tool-specific variables only when the integration needs them, and preserve user values.

### 14.3 No installation

Startup MUST NOT install tools, attempt package-manager recovery, download dependencies, or modify installations.

## 15. Security Requirements

- Never embed credentials, tokens, or keys in configuration.
- Never print sensitive values.
- Do not trust unvalidated path values or build paths unsafely.
- Do not escalate privileges or change system-wide configuration.
- Preserve inherited security-related variables unless policy authorizes a change.

### 15.1 PATH security

Do not introduce untrusted or user-writable directories into privileged environments, or assume a user `PATH` suits elevated processes.

Secret management is out of scope and would need a separate security design.

## 16. Performance Requirements

Initialization SHOULD avoid repeated parsing, unnecessary subprocesses, package queries, recursive filesystem scans, network access, and redundant detection or work across stages. Cache only state that remains valid.

Measure each shell and relevant context separately.

## 17. Diagnostics and Validation

### 17.1 Diagnostics

Shell Config SHOULD offer a way to inspect shell and version, platform, architecture, startup context, `PATH` entry count, missing or duplicate entries, available tools, variable presence, and capabilities. Secret values MUST NOT appear.

### 17.2 Static validation

CI MUST check syntax natively, using commands verified against the minimum supported versions.

| Shell | Validation |
|---|---|
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell 7+ | PowerShell parser |
| Nushell | Nushell parser |

Static checks do not establish runtime correctness.

### 17.3 Behavioral validation

Tests SHOULD cover precedence, preservation, export behavior, `PATH` rules, missing directories, platform detection, propagation, repeated initialization, startup contexts, and missing integrations.

### 17.4 Platform validation and evidence

Validate representative Linux, macOS, and Windows environments, treating native Windows, WSL, MSYS2, and Git Bash separately.

Parsing alone does not verify a combination. Record the operating system, shell and version, environment, startup context, tests, limitations, and date. Classify support according to [Shell and Platform Support](./shell-support.md).

## 18. Architectural Constraints

1. Each shell uses native environment mechanisms.
2. Existing values are preserved unless explicitly overridden.
3. `PATH` changes are deterministic, idempotent, and documented.
4. Platform detection distinguishes relevant environments.
5. Shell Config does not provision system-wide settings or install software.
6. Application integrations remain optional and documented.
7. Propagation remains predictable.
8. Configuration contains no secrets, and diagnostics expose none.
9. Initialization is lightweight and follows the startup lifecycle.
10. Non-interactive execution does not depend on interactive setup.
11. Compatibility claims require evidence.
12. PowerShell support targets 7+.

## 19. Decisions Required Before Implementation

- Managed environment variables.
- `PATH` ordering and missing-directory diagnostics.
- Platform and capability detection design.
- XDG integration requirements.
- Diagnostics interface.
- Startup-context requirements.
- Compatibility test matrix.
- Minimum shell versions and exact validation commands.

Record each decision before making it an implementation requirement.

## 20. Acceptance Criteria

- [ ] Responsibilities and boundaries are explicit.
- [ ] Native mechanisms are defined for all five shells.
- [ ] Precedence and preservation are documented.
- [ ] `PATH` behavior is deterministic, idempotent, and documented.
- [ ] Platform detection distinguishes Windows, WSL, MSYS2, and Git Bash.
- [ ] XDG and propagation behavior are documented.
- [ ] Startup requirements align with the lifecycle.
- [ ] Integrations remain optional.
- [ ] Security and performance requirements are testable.
- [ ] Validation covers the declared targets.
- [ ] Open decisions are resolved or tracked.

## 21. References

- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell: about_Environment_Variables](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables?view=powershell-7.5)
- [Nushell: Environment](https://www.nushell.sh/book/environment.html)
- [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/)

---

**HETFS LTD.** Code for a Brighter Future.
