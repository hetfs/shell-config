# Repository Boundaries

**Clear ownership. Native implementations. Independent responsibilities.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Boundary Principles](#2-boundary-principles)
3. [Official Project Scope](#3-official-project-scope)
4. [Ownership Model](#4-ownership-model)
5. [Project Responsibilities](#5-project-responsibilities)
6. [Out-of-Scope Responsibilities](#6-out-of-scope-responsibilities)
7. [Repository Organization](#7-repository-organization)
8. [Internal Component Boundaries](#8-internal-component-boundaries)
9. [Shell Isolation and Shared Conventions](#9-shell-isolation-and-shared-conventions)
10. [External Integration Boundaries](#10-external-integration-boundaries)
11. [Dependency Direction](#11-dependency-direction)
12. [Configuration Loading and Deployment](#12-configuration-loading-and-deployment)
13. [Cross-Project Boundaries](#13-cross-project-boundaries)
14. [Change Management](#14-change-management)
15. [Conflict Resolution](#15-conflict-resolution)
16. [Security and Reliability](#16-security-and-reliability)
17. [Testing and Validation Responsibilities](#17-testing-and-validation-responsibilities)
18. [Architectural Constraints](#18-architectural-constraints)
19. [Decisions Requiring Explicit Approval](#19-decisions-requiring-explicit-approval)
20. [Acceptance Criteria](#20-acceptance-criteria)
21. [Related Documents](#21-related-documents)

---

## 1. Purpose

This document defines what HETFS Shell Config owns, where its boundaries lie, and how it integrates with users, external tools, platforms, and other projects. It aims to prevent duplicated or conflicting responsibilities.

It is architectural policy and does not imply that any component or deployment mechanism is implemented.

## 2. Boundary Principles

| Principle | Requirement |
|---|---|
| Single responsibility | Each component has a defined purpose and no unrelated functionality. |
| Native | Each shell keeps its own language, conventions, startup behavior, and execution model. |
| Explicit ownership | Every asset has an owner. Nothing silently takes over another's files or resources. |
| Explicit integration | Prerequisites, initialization, ownership, and failure handling are documented. No reliance on undocumented paths, variables, or install methods. |
| Independent | Each shell can be understood, changed, and tested on its own. |
| Minimal dependencies | Prefer native capabilities. External tools are optional unless a decision says otherwise. |
| Safe boundaries | No undocumented side effects on other components, projects, applications, or user files. |

## 3. Official Project Scope

| Shell | Shell Config provides |
|---|---|
| [Bash](https://www.gnu.org/software/bash/) | Native configuration |
| [Zsh](https://www.zsh.org/) | Native configuration |
| [Fish](https://fishshell.com/) | Native configuration |
| [PowerShell 7+](https://github.com/PowerShell/PowerShell) | Approved shell-side integration only |
| [Nushell](https://www.nushell.sh/) | Native configuration |

PowerShell profile management belongs to [pwsh-config](https://github.com/hetfs/pwsh-config). Windows PowerShell 5.1 is out of scope.

Adding a shell requires an explicit architectural decision. Platform support is classified and validated per shell.

## 4. Ownership Model

Ownership follows responsibility, not whether Shell Config reads or interacts with an asset.

| Category | Examples | Rule |
|---|---|---|
| Shell Config-owned | Modules, aliases, functions, completion, prompt setup, key bindings, diagnostics, tests, docs | Maintained here |
| User-owned | Personal aliases, overrides, unmanaged startup files, preferences | Never silently overwritten, deleted, or modified |
| External tool-owned | fzf, Starship, Git, eza, Neovim, and terminal configuration | Integrate without taking ownership |
| Platform-owned | OS settings, system paths, package managers, services, system startup files | Detect and adapt only |

For any user file Shell Config loads, document its location, order, failure behavior, and ownership.

## 5. Project Responsibilities

### 5.1 Native shell configuration

Initialization, interactive behavior, environment and session `PATH`, aliases, functions, abbreviations, completion, prompt integration, key bindings, and command behavior, each using native mechanisms.

### 5.2 Detection

Operating system, shell and version, execution environment, executables, paths, user configuration locations, and optional features. Native Windows, WSL, MSYS2, and Git Bash are distinguished where behavior differs. Detection never becomes provisioning.

### 5.3 Module initialization

Module boundaries, prerequisites, loading, capability checks, duplicate prevention, predictable startup, and isolation of optional failures.

### 5.4 Environment

Approved variables, session `PATH` entries, documented defaults, preservation of inherited values, and validation. This is not system provisioning.

### 5.5 External tools

Shell Config owns only shell-side integration of optional tools, such as `bat`, `direnv`, `eza`, `fd`, `fzf`, `ripgrep`, `starship`, `yazi`, and `zoxide`. These are examples, not dependencies.

It MAY detect them, initialize their shell integrations, define related aliases and functions, and document compatibility. It MUST NOT install, update, remove, or package them, assume an installation method, or take over their native configuration without an explicit decision. A missing tool never blocks startup.

### 5.6 Validation

Syntax, contracts, module loading, startup regressions, environment, platforms, integrations, deployment safety where it exists, and documentation. Every supported shell needs appropriate coverage.

## 6. Out-of-Scope Responsibilities

| Area | Not owned by Shell Config |
|---|---|
| Operating system | Installation, upgrades, provisioning, packages, services, system-wide environment |
| Tool lifecycle | Installing, updating, removing, versioning, or repairing tools and repositories |
| Application configuration | Editors, terminals, themes, application plugins, settings, and data |
| General provisioning | Development environment setup beyond the shell session |
| User dotfiles | General deployment or synchronization |

Shell commands MAY interact with applications without owning their configuration. Where another project owns user-level deployment, integrate through an explicit contract instead of duplicating it.

## 7. Repository Organization

### 7.1 Shell directories

Each shell has an identifiable boundary, preferably a top-level directory: `bash/`, `zsh/`, `fish/`, `powershell/`, `nushell/`. Tests SHOULD mirror this. No implementation may depend on another shell's source files.

### 7.2 Shared resources

Documentation, contract tests, CI, development tooling, metadata, and contribution guidelines MAY be shared. They define conventions and validation, not cross-shell runtime dependencies.

### 7.3 Structural changes

Layout changes MUST keep ownership clear. Review any shared implementation layer for runtime dependencies, duplicated state, hidden synchronization, needless abstraction, and loss of native behavior. A shared directory does not imply shared runtime behavior.

## 8. Internal Component Boundaries

| Component | Owns | Does not own |
|---|---|---|
| Shell configuration | Native behavior | Other shells' internals |
| Environment management | Session environment | System provisioning |
| Platform detection | OS, shell, capabilities | OS provisioning |
| Module initialization | Loading and prerequisites | Software installation |
| Optional integrations | Shell-side setup | Installation and native configuration |
| Functions and aliases | Project commands | User definitions |
| Prompt integration | Shell-side setup | Prompt application configuration |
| Validation | This repository's behavior | Unrelated applications |
| Documentation | Repository contracts | Unapproved external policy |

Components communicate through documented interfaces and keep implementation details private.

## 9. Shell Isolation and Shared Conventions

### 9.1 Isolation

Shell code MUST NOT be loaded by an incompatible shell, or assume another shell's syntax, functions, variables, or startup files.

### 9.2 Conventions

Conventions for naming, documentation, modules, errors, compatibility, validation, and ownership are shared. Source code and loaders need not be.

### 9.3 Equivalent functionality

Equivalent features respect native behavior, such as Fish's completion model, Nushell's structured data, and PowerShell's object pipeline. Do not force them into one abstraction.

### 9.4 Unavailable features

A feature missing from one shell MUST NOT make its configuration fail. Document unsupported behavior.

## 10. External Integration Boundaries

- **Executables:** check availability, avoid hardcoded paths and package-manager assumptions, and document compatibility.
- **Environment:** respect interactive, login, and platform differences, and change no unrelated or persistent state.
- **Applications:** commands and hooks stay at the shell boundary, without managing application configuration.
- **Failure:** a missing or failing integration never blocks unrelated configuration or becomes a core prerequisite.

## 11. Dependency Direction

1. No module requires another shell's runtime.
2. Shared documentation does not depend on implementation details.
3. External integrations are optional unless explicitly declared otherwise.
4. Platform detection does not require external applications.
5. Module initialization installs and updates nothing.
6. Components SHOULD be testable independently.
7. Modules avoid circular dependencies.
8. Core behavior does not require application-owned or user-owned configuration unless documented.

## 12. Configuration Loading and Deployment

### 12.1 Loading

Each shell uses native startup mechanisms. Document entry points, required and optional modules, order, execution contexts, failure behavior, and user overrides. A module MUST NOT load another only to reuse its side effects.

### 12.2 User configuration

For a supported local file, document its location, load time, whether it is optional, error handling, and interaction with project definitions. Startup MUST NOT create or modify user files.

### 12.3 Deployment

Deployment, if implemented, is separate from startup and manages only declared Shell Config-owned assets. It MUST document managed assets, destinations, conflict handling, and recovery, and MUST NOT silently overwrite existing files. See the [Configuration Contract](./configuration-contract.md).

## 13. Cross-Project Boundaries

Related projects such as pwsh-config, nvim-config, and wezterm-config own their own configuration. Shell Config MUST NOT duplicate it or depend on it for core startup. Any integration needs a documented, agreed contract.

## 14. Change Management

Changes to ownership, scope, dependencies, or startup behavior MUST be documented and reviewed before implementation, with migration steps for breaking changes.

## 15. Conflict Resolution

When ownership is unclear, leave the asset unchanged until a decision is recorded. User-owned files are never overwritten to resolve a conflict. Command conflicts follow `HETFS_CONFIG_PRECEDENCE`.

## 16. Security and Reliability

Components respect the [Security Policy](../../SECURITY.md). Startup requires no privileges or network, evaluates no untrusted input, and isolates optional failures.

## 17. Testing and Validation Responsibilities

Each shell is validated in its native runtime. Boundary tests SHOULD confirm that user files are unchanged, missing tools are tolerated, and no shell loads another's code. Compatibility claims require recorded evidence.

## 18. Architectural Constraints

1. Implementations stay native and independent.
2. Every asset has an owner.
3. User files are never silently changed.
4. Startup installs and downloads nothing.
5. External tools stay optional.
6. Deployment stays separate from startup.

## 19. Decisions Requiring Explicit Approval

- Adding or removing a supported shell.
- Changing ownership boundaries.
- Adding a mandatory dependency.
- Introducing a shared runtime or generator layer.
- Introducing deployment.
- Defining a cross-repository contract.

## 20. Acceptance Criteria

- [ ] Ownership categories and project scope are agreed.
- [ ] The PowerShell boundary with pwsh-config is settled.
- [ ] Shell isolation and dependency rules are testable.
- [ ] Loading and user override behavior are documented.
- [ ] Related documents agree with this one.

## 21. Related Documents

- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-support.md)
- [Contributing](../../CONTRIBUTING.md)

---

**HETFS LTD.** Code for a Brighter Future.
