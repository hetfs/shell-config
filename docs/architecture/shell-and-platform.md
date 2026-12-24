# Shell and Platform Support

**Five shells. Multiple platforms. One evidence-based support policy.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Support Principles](#2-support-principles)
3. [Official Shells](#3-official-shells)
4. [Development Scope and Sequence](#4-development-scope-and-sequence)
5. [Operating System Targets](#5-operating-system-targets)
6. [Shell-Specific Requirements](#6-shell-specific-requirements)
7. [Compatibility Classification](#7-compatibility-classification)
8. [Compatibility Matrix](#8-compatibility-matrix)
9. [External Tool Compatibility](#9-external-tool-compatibility)
10. [Validation Requirements](#10-validation-requirements)
11. [Continuous Integration](#11-continuous-integration)
12. [Version Policy](#12-version-policy)
13. [Failure Handling](#13-failure-handling)
14. [Support Lifecycle](#14-support-lifecycle)
15. [Outstanding Decisions](#15-outstanding-decisions)
16. [Acceptance Criteria](#16-acceptance-criteria)
17. [References](#17-references)

---

## 1. Purpose

This document defines HETFS Shell Config's shells, minimum versions, platform targets, compatibility classifications, validation requirements, and support lifecycle.

It separates three things: an intended target, an implementation in progress, and a validated compatibility commitment. A combination MUST NOT be called supported merely because configuration exists or syntax checks pass.

## 2. Support Principles

| Principle | Requirement |
|---|---|
| Native | Use each shell's own language, runtime, and startup mechanisms. |
| Explicit | Document minimum versions, platforms, and limitations. |
| Capability-based | Check required capabilities before using them. |
| Graceful | Optional features never prevent startup. |
| Evidence-based | Claims require recorded validation. |
| Independent | Evaluate each shell and platform combination separately. |
| Portable | Assume no distribution, package manager, or installation path. |
| Bounded | Keep shell configuration separate from provisioning and application management. |

This policy covers core configuration. Optional integrations have their own requirements and do not determine whether a shell is supported.

## 3. Official Shells

| Shell | Minimum version | Implementation status |
|---|---|---|
| [Bash](https://www.gnu.org/software/bash/) | 4.4 | In progress |
| [Zsh](https://www.zsh.org/) | To be established | In progress |
| [Fish](https://fishshell.com/) | To be established | Planned |
| [PowerShell](https://github.com/PowerShell/PowerShell) | 7.0 | Planned |
| [Nushell](https://www.nushell.sh/) | To be established | Planned |

These are requirements and development statuses, not certifications.

### 3.1 Minimum versions

Each shell MUST have a documented minimum before it is considered stable, based on the features used, upstream support and security maintenance, required capabilities, available validation environments, and integration dependencies. Recency alone is not a reason.

### 3.2 PowerShell boundary

Only PowerShell 7.0 or newer is in scope. Windows PowerShell 5.1 is excluded. Profile lifecycle and deployment belong to [pwsh-config](https://github.com/hetfs/pwsh-config), and Shell Config MUST NOT compete with it.

### 3.3 Version verification

Features with a minimum version MUST check it natively. Unsupported versions MUST NOT run initialization that depends on unavailable features.

## 4. Development Scope and Sequence

The order is Bash, Zsh, Fish, PowerShell 7+, then Nushell. It sets priorities only and does not reduce long-term scope. Every shell meets the same architectural requirements natively.

## 5. Operating System Targets

### 5.1 Overview

| Shell | Linux | macOS | Windows |
|---|---|---|---|
| Bash | Target | Target | Environment-dependent |
| Zsh | Target | Target | Environment-dependent |
| Fish | Target | Target | Environment-dependent |
| PowerShell 7+ | Target | Target | Target |
| Nushell | Target | Target | Target |

A target is not a guarantee.

### 5.2 Linux

Account for differences in distributions, layouts, executable locations, and utilities. Prefer native features, detect optional capabilities, and document unavoidable distribution-specific behavior. One distribution's results do not cover others.

### 5.3 macOS

Account for shell versions, architecture, login sessions, and executable locations. Do not assume the system shell is the interactive shell, that utilities or Homebrew are present, or that directories are fixed. The system Bash 3.2 does not meet the 4.4 minimum.

### 5.4 Windows

| Environment | Description |
|---|---|
| Native Windows | Shell running directly on Windows |
| WSL | Linux through Windows Subsystem for Linux |
| MSYS2 | Unix-like runtime with its own filesystem conventions |
| Git Bash | Bash provided by Git for Windows |

These are not interchangeable. Shells in WSL count as Linux execution, and WSL is validated separately from native Linux. MSYS2 and Git Bash each require validation before any claim.

### 5.5 Architecture

Where relevant, record x86-64 or ARM64.

## 6. Shell-Specific Requirements

| Shell | Considerations | Requirements |
|---|---|---|
| Bash | Startup modes, arrays, completion, history | Preserve startup semantics and keep interactive behavior out of scripts. |
| Zsh | Startup precedence, completion, widgets, bindings, prompt | Use native features, independent of Bash. |
| Fish | Autoloading, universal variables, events, completion, paths | Use native syntax and never source Bash or Zsh files. |
| PowerShell 7+ | Profile scopes, modules, providers, execution contexts | Use native mechanisms and avoid Windows-only assumptions. |
| Nushell | Structured pipelines, environment, configuration files | Preserve structured data and assume no POSIX semantics. |

### 6.1 Native implementation

Shared requirements never justify sourcing another shell's configuration, translating syntax at runtime, a shared alias or function registry, cross-shell synchronization, or assuming identical startup behavior.

### 6.2 Startup behavior

Distinguish login, interactive, and non-interactive contexts where they apply. Interactive features MUST NOT load unnecessarily in scripts or automation.

### 6.3 Ownership

Follow the [Configuration Contract](./configuration-contract.md). User definitions are preserved by default, and `HETFS_CONFIG_PRECEDENCE` is implemented natively.

### 6.4 PowerShell profiles

Shell Config MAY provide approved session-level integration, but MUST NOT replace or compete with profile management.

## 7. Compatibility Classification

| Classification | Criteria |
|---|---|
| Supported | Minimum version met, core, startup, and regression tests pass, limitations documented, and the environment is maintained in validation. |
| Partially supported | Core functionality is validated, but features, environments, integrations, or validation remain incomplete. |
| Unsupported | Out of scope, missing a required capability, or blocked by a critical incompatibility. |

**Pending validation** is a tracking state, not a classification, and MUST NOT be presented as support. Implementation progress is tracked separately.

### 7.1 Evidence

Every claim MUST record shell and version, operating system and version, environment, architecture where relevant, commands and tests, outcome and exit status, limitations and skips, and the date of the latest successful run.

## 8. Compatibility Matrix

| Shell | Linux | macOS | Windows |
|---|---|---|---|
| Bash 4.4+ | Pending | Pending | Pending (environment-dependent) |
| Zsh | Pending | Pending | Pending (environment-dependent) |
| Fish | Pending | Pending | Pending (environment-dependent) |
| PowerShell 7+ | Pending | Pending | Pending |
| Nushell | Pending | Pending | Pending |

Update an entry only when its requirements are met. Results never transfer between systems, versions, or environments.

## 9. External Tool Compatibility

Tools are optional. Each integration MUST document its executable and discovery, shells and platforms, version or capabilities, initialization, interactivity requirements, ownership, disable and override controls, failure behavior, and tests.

- A missing tool is skipped. Startup never installs, downloads, updates, or configures it.
- Presence does not prove compatibility. Check versions and options only as far as the integration needs.
- A failing integration MUST NOT block unrelated modules or core configuration.

## 10. Validation Requirements

### 10.1 Syntax

| Shell | Mechanism |
|---|---|
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell 7+ | PowerShell parser |
| Nushell | Nushell parser |

Verify commands against the minimum version. Syntax checks do not prove runtime correctness.

### 10.2 Runtime

Cover startup files, login and interactive modes, module loading and isolation, missing executables, initialization failures, environment preservation, `PATH` integrity, user precedence, and exit statuses.

### 10.3 Platforms

Test each operating system and environment independently, including paths, discovery, variables, filesystem behavior, and capabilities.

### 10.4 Regressions

Changes MUST NOT break native behavior, add unexpected output, load interactive features in scripts, overwrite user definitions unexpectedly, duplicate `PATH` entries, add unnecessary dependencies, or let optional failures block other modules.

### 10.5 Evidence

A test is passing only if it ran and was recorded. A skip is not a pass.

## 11. Continuous Integration

CI SHOULD validate each declared combination independently: syntax, minimum versions, startup, modules, regressions, controlled integration tests, and platform checks. Report unavailable environments explicitly. A passing run is evidence only for what it tested.

## 12. Version Policy

Raising a minimum requires a documented decision that:

1. States the technical, security, or maintenance reason.
2. Identifies affected shells, platforms, and integrations.
3. Assesses impact on existing configuration.
4. Updates requirements, documentation, and CI.
5. Documents migration and announces breaking changes before release.

Versions approaching or past upstream maintenance MUST be reviewed. A minimum MUST NOT be lowered without compatibility evidence.

## 13. Failure Handling

| Condition | Behavior |
|---|---|
| Unsupported shell version | Report it and skip dependent initialization. |
| Missing optional executable or file | Continue without it. |
| Missing required capability | Disable the component and report why. |
| Optional integration failure | Continue other initialization. |
| Invalid core configuration | Report it and avoid unsafe initialization. |
| Unsupported platform feature | Skip it. |
| Failed validation environment | Record it as unvalidated. |

Never report success for a failed step, and never expose secrets in diagnostics.

## 14. Support Lifecycle

Review status when shells change behavior or near end of maintenance, operating systems change shell distribution or startup, capabilities are deprecated, CI coverage becomes unreliable, critical regressions appear, or integrations change their contracts.

### 14.1 Deprecation

1. Document the reason and affected targets.
2. Assess compatibility and migration impact.
3. Update the matrix.
4. Announce the change with migration guidance.
5. Remove validation only after the decision is final.

### 14.2 Reinstatement

A target MAY return after its requirements are reviewed and validation evidence exists.

## 15. Outstanding Decisions

- [ ] Minimum versions for Zsh, Fish, and Nushell.
- [ ] Whether to raise the PowerShell minimum to a release still in upstream support.
- [ ] CI confirmation of Bash 4.4+.
- [ ] Windows environments targeted for Bash and Zsh.
- [ ] Windows validation requirements for Fish.
- [ ] Minimum versions for integrations.
- [ ] Maintained CI matrix.
- [ ] Stable commitments per combination.

Resolve these before publishing stable guarantees.

## 16. Acceptance Criteria

- [ ] All five shells are documented.
- [ ] Bash and PowerShell baselines are declared, with 5.1 excluded.
- [ ] Platform targets and Windows environments are distinguished.
- [ ] Shell requirements are documented.
- [ ] Development order is distinct from support scope.
- [ ] Classifications and pending validation are distinct.
- [ ] The matrix reflects actual validation.
- [ ] Syntax and runtime requirements are established.
- [ ] Integrations are treated independently.
- [ ] Version changes and deprecation follow a process.
- [ ] Claims require evidence.

## 17. References

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell Documentation](https://learn.microsoft.com/powershell/)
- [PowerShell Support Lifecycle](https://learn.microsoft.com/powershell/scripting/install/powershell-support-lifecycle)
- [Nushell Book](https://www.nushell.sh/book/)
- [HETFS pwsh-config](https://github.com/hetfs/pwsh-config)
- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Repository Boundaries](./repository-boundaries.md)

---

**HETFS LTD.** Code for a Brighter Future.
