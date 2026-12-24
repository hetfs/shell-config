# Repository Boundaries

**Clear ownership. Native implementations. Independent responsibilities.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.3 |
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

This document defines what HETFS Shell Config owns, where its boundaries lie, and how it integrates with users, external tools, platforms, and related projects. It aims to prevent duplicated responsibilities, conflicting ownership, hidden dependencies, and unintended changes to user or application state.

It is architectural policy and does not imply that any component, integration, or deployment mechanism is implemented.

## 2. Boundary Principles

| Principle | Requirement |
|---|---|
| Single responsibility | Each component has a defined purpose and no unrelated functionality. |
| Native | Each shell uses its own language, conventions, startup behavior, and execution model. |
| Explicit ownership | Every managed asset has an owner, and nothing silently takes over another's resources. |
| Explicit integration | Prerequisites, initialization, ownership, and failure handling are documented. |
| Independent | Each shell can be understood, changed, and tested on its own. |
| Minimal dependencies | Prefer native capabilities. External tools are optional unless approved as mandatory. |
| Safe boundaries | No undocumented side effects on other components, projects, applications, or user files. |
| Reversible changes | Changes to managed assets have documented conflict handling and recovery. |

## 3. Official Project Scope

| Shell | Project responsibility |
|---|---|
| [Bash](https://www.gnu.org/software/bash/) | Native shell configuration |
| [Zsh](https://www.zsh.org/) | Native shell configuration |
| [Fish](https://fishshell.com/) | Native shell configuration |
| [PowerShell 7+](https://github.com/PowerShell/PowerShell) | Explicitly approved shell-side integration |
| [Nushell](https://www.nushell.sh/) | Native shell configuration |

Windows PowerShell 5.1 is excluded.

PowerShell profile lifecycle, configuration, and deployment belong to [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile), and Shell Config MUST NOT duplicate them. The `powershell/` directory holds only approved shell-side integration and confers no ownership of profiles.

Adding or removing a shell requires an explicit architectural decision. Compatibility is classified and validated per shell and execution environment.

## 4. Ownership Model

Ownership follows responsibility, not whether Shell Config reads, detects, or interacts with an asset.

| Category | Examples | Rule |
|---|---|---|
| Shell Config-owned | Modules, aliases, functions, completion, prompt setup, key bindings, diagnostics, tests, documentation | Maintained here |
| User-owned | Personal aliases, functions, overrides, unmanaged startup files, preferences | Preserved unless the user configures an approved override |
| External tool-owned | fzf, Starship, Git, eza, Neovim, terminal configuration, plugins | Integrated without taking ownership |
| Platform-owned | System settings, paths, package managers, services, startup files | Detected and adapted to, not managed |

For every user file Shell Config loads, document its location and discovery, when it loads, whether it is required, its position relative to project configuration, failure behavior, and conflict resolution. Sourcing a file does not make it project-owned.

## 5. Project Responsibilities

### 5.1 Native shell configuration

Interactive initialization, session environment and `PATH`, aliases, functions, abbreviations, completion, command discovery, prompt integration, key bindings, diagnostics, and startup controls, each following the shell's native execution model.

### 5.2 Detection

Shell Config MAY detect operating system, shell version, execution environment, executables, capabilities, user configuration locations, and integration prerequisites. It distinguishes native Windows, WSL, MSYS2, and Git Bash where behavior differs. Detection MUST NOT provision or modify anything.

### 5.3 Module initialization

Module boundaries, prerequisite checks, loading order, duplicate prevention, required and optional handling, diagnostics, and failure isolation. Missing optional components MUST NOT block other configuration.

### 5.4 Environment management

Documented defaults, session `PATH` entries, preservation of inherited values, shell-specific behavior, and validation. System-wide and persistent configuration are not included.

### 5.5 External tool integration

Shell Config owns only the shell-side integration of optional tools, such as `bat`, `direnv`, `eza`, `fd`, `fzf`, `ripgrep`, `starship`, `yazi`, and `zoxide`. These are examples, not dependencies.

It MAY detect executables, initialize integrations, define aliases and functions, set documented session variables, and report unavailable features.

It MUST NOT install, update, remove, or package tools, assume an installation method, take ownership of application configuration, or modify application settings without an explicit decision. A missing tool never blocks startup.

### 5.6 Validation

Syntax checks, contracts, module loading and failures, startup regressions, environment and ownership behavior, platforms, integrations, deployment safety where it exists, and documentation consistency. Every supported shell needs native validation.

## 6. Out-of-Scope Responsibilities

| Area | Not owned by Shell Config |
|---|---|
| Operating system | Installation, upgrades, provisioning, packages, services, system-wide environment |
| Tool lifecycle | Installing, updating, removing, versioning, or repairing tools and repositories |
| Application configuration | Editors, terminals, themes, plugins, settings, and data |
| General provisioning | Development environment setup beyond the shell session |
| User dotfiles | Deployment, synchronization, and chezmoi management |
| PowerShell profiles | Creation, deployment, updates, and configuration |

Shell commands MAY interact with applications without owning their configuration. Where another project owns deployment or configuration, integrate through an explicit contract.

## 7. Repository Organization

### 7.1 Shell directories

```text
bash/
zsh/
fish/
powershell/
nushell/
tests/
├── bash/
├── zsh/
├── fish/
├── powershell/
└── nushell/
```

This is the preferred layout, with tests mirroring implementations. No shell may depend on another's source, syntax, runtime, or startup configuration.

### 7.2 Shared resources

Documentation, contracts, contract tests, validation tooling, CI, contribution guidelines, and metadata MAY be shared. They MUST NOT create cross-shell runtime dependencies or hidden synchronization.

### 7.3 Structural changes

Changes MUST keep ownership and independence clear. Review any shared implementation layer for runtime dependencies, synchronized state, hidden behavior, needless abstraction, loss of native behavior, and maintenance cost. A shared directory does not imply shared runtime behavior.

## 8. Internal Component Boundaries

| Component | Owns | Does not own |
|---|---|---|
| Shell configuration | Native behavior | Other shells' internals |
| Environment management | Session environment | System provisioning |
| Platform detection | OS, shell, runtime, capabilities | OS provisioning |
| Module initialization | Loading, prerequisites, failures | Software installation |
| Optional integrations | Shell-side setup | Tool lifecycle and configuration |
| Functions and aliases | Project commands | User definitions |
| Prompt integration | Shell-side setup | Prompt application configuration |
| Validation | This repository's behavior | Unrelated applications |
| Documentation | Repository contracts | External project policies |

Components communicate through documented interfaces and keep implementation details private.

## 9. Shell Isolation and Shared Conventions

### 9.1 Isolation

Shell code MUST NOT be loaded by an incompatible shell, or assume another shell's syntax, commands, variables, startup files, completion, prompt, or runtime behavior.

### 9.2 Conventions

Naming, documentation, module organization, error reporting, compatibility, validation, and ownership principles are shared. Source, loaders, and runtime behavior stay native.

### 9.3 Equivalent functionality

Respect native models, such as Fish's functions and completions, Nushell's structured pipelines, PowerShell's object pipeline, and the differing startup of Bash and Zsh. Equivalence requires no identical implementation or shared abstraction.

### 9.4 Unavailable features

A missing feature MUST NOT fail a shell's configuration. Document it, and do not add compatibility layers only to force parity.

## 10. External Integration Boundaries

| Boundary | Requirements |
|---|---|
| Executables | Check availability, avoid hardcoded paths and package-manager assumptions, respect platform differences, and document versions. |
| Environment | Respect interactive and login modes, platform conventions, user values, and session scope. Change no persistent state. |
| Applications | Keep commands and hooks at the shell boundary. Installation, plugins, themes, and configuration belong to their owners. |
| Failure | Never block unrelated configuration, and report usefully without sensitive data. |

## 11. Dependency Direction

1. No shell requires another's runtime.
2. Shared conventions create no implementation dependencies.
3. Integrations are optional unless explicitly approved as mandatory.
4. Platform detection needs no external application.
5. Module initialization installs and updates nothing.
6. Components SHOULD be independently testable.
7. Modules MUST NOT depend circularly.
8. Core behavior MUST NOT require user or application configuration unless documented.
9. Cross-project integrations use documented contracts, not implementation details.

## 12. Configuration Loading and Deployment

### 12.1 Startup

Each shell uses native mechanisms and documents entry points, modules, order, interactive behavior, failures, and overrides. A module MUST NOT load another to reuse undocumented side effects. Startup MUST NOT install, download, clone, or provision directories.

### 12.2 User configuration

For each extension point, document location, discovery, order, whether it is required, error handling, ownership, and precedence. Startup MUST NOT create or modify user files. Claim an override mechanism only once it exists and is validated.

### 12.3 Setup and provisioning

Setup scripts are separate from startup and MAY create declared state directories or migrate data. They MUST act only on declared destinations, validate inputs, preserve data, overwrite nothing without authorization, report failures, and be safe to repeat where applicable.

### 12.4 Deployment

Deployment, where implemented, is separate from startup and manages only declared Shell Config assets. Document files, destinations, ownership, conflicts, existing-file behavior, and recovery. It MUST NOT silently overwrite user-owned or externally managed files. See the [Configuration Contract](./configuration-contract.md).

## 13. Cross-Project Boundaries

| Project | Owns |
|---|---|
| [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) | PowerShell 7+ profile lifecycle, deployment, and configuration |
| [HETFS Archdotfiles](https://github.com/hetfs/archdotfiles) | User dotfiles, templates, and chezmoi management |
| [HETFS Neovim Config](https://github.com/hetfs/nvim-config) | Neovim configuration |
| [HETFS WezTerm Config](https://github.com/hetfs/wezterm-config) | WezTerm configuration |
| [HETFS Arch-Hyprland](https://github.com/hetfs/Arch-hyprland) | Arch Linux installation, system setup, and Hyprland integration |

Shell Config MUST NOT duplicate these or depend on them for core startup. Integration requires an identified boundary, agreed contract, documented interfaces, defined failure behavior, and validation. It transfers no ownership.

## 14. Change Management

Changes to ownership, scope, dependencies, startup, or deployment MUST be reviewed before implementation. A proposal identifies the component and owner, reason, dependencies, compatibility, user-visible changes, tests, and documentation. Breaking changes MUST include migration steps.

## 15. Conflict Resolution

When ownership is unclear, leave the asset unchanged until a decision is recorded. Never modify user files to resolve a conflict.

### 15.1 Definition precedence

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` | Preserve existing user aliases and functions. |
| `hetfs` | HETFS definitions take precedence. |
| Unset | Same as `user`. |
| Invalid | Same as `user`, and SHOULD warn. |

Each shell implements this natively, with no shared registry, synchronization, or runtime. Installed executables do not block HETFS aliases or functions. A local file's load order determines whether it can override HETFS definitions. Document actual behavior and limits, and claim no parity that does not exist.

## 16. Security and Reliability

Components follow the [Security Policy](../../SECURITY.md). For every shell:

- Startup needs no privileges or network and installs nothing.
- External input is validated and untrusted input never executed.
- Optional failures are isolated.
- User data is preserved.
- Diagnostics expose no secrets.
- Setup and deployment use explicit destinations and safe conflict handling.

## 17. Testing and Validation Responsibilities

Validate each shell natively against its minimum version. Boundary tests SHOULD confirm that:

- User files are unchanged and precedence is honored.
- Missing tools and optional failures are tolerated.
- Non-interactive startup is safe, with no provisioning or network access.
- No shell loads another's code.
- Setup and deployment preserve existing files.

Claims require recorded evidence: shell and version, environment, command, exit status, summary, skips, and date. A test script's presence does not mean it passes.

## 18. Architectural Constraints

1. Implementations are native and independent.
2. Every managed asset has an owner.
3. User configuration is preserved by default.
4. Startup installs, downloads, and provisions nothing.
5. External tools are optional unless approved otherwise.
6. Setup and deployment stay separate from startup.
7. Cross-project integrations use documented contracts.
8. Shared conventions never become runtime dependencies.
9. Precedence is explicit and native.
10. Compatibility claims require evidence.

## 19. Decisions Requiring Explicit Approval

- Adding or removing a shell.
- Changing project or asset ownership.
- Adding a mandatory dependency.
- Introducing a shared runtime, generator, or synchronization layer.
- Introducing or changing deployment.
- Changing the precedence contract.
- Establishing a cross-repository contract.
- Changing startup in ways that affect existing user configuration.
- Expanding into system or application provisioning.

## 20. Acceptance Criteria

- [ ] Scope and ownership categories are agreed.
- [ ] PowerShell profiles remain with HETFS PowerShell Profile.
- [ ] Archdotfiles keeps user dotfiles and chezmoi.
- [ ] Isolation and dependency rules are enforceable.
- [ ] Startup, setup, and deployment are separate.
- [ ] Precedence and user configuration are documented per shell.
- [ ] Integrations and cross-project contracts are explicit.
- [ ] Related documents agree.
- [ ] Tests validate ownership, isolation, and startup safety.

## 21. Related Documents

- [Configuration Contract](./configuration-contract.md)
- [System Architecture](./architecture.md)
- [Architecture Overview](./overview.md)
- [Module Design](./module-design.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Environment Management](./environment-management.md)
- [External Tool Integration](./external-tool-integration.md)
- [Shell and Platform Support](./shell-support.md)
- [Feature Parity](../PARITY.md)
- [Contributing](../../CONTRIBUTING.md)

---

**HETFS LTD.** Code for a Brighter Future.
