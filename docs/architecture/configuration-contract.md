# Configuration Contract

<div align="center">

**Predictable initialization. Explicit ownership. Safe configuration.**

</div>

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Configuration Principles](#2-configuration-principles)
3. [Configuration Ownership](#3-configuration-ownership)
4. [Configuration Entry Points](#4-configuration-entry-points)
5. [Configuration Module Contract](#5-configuration-module-contract)
6. [Environment Management Contract](#6-environment-management-contract)
7. [Optional Integration Contract](#7-optional-integration-contract)
8. [Functions, Aliases, and Command Overrides](#8-functions-aliases-and-command-overrides)
9. [Prompt and Interactive Behavior](#9-prompt-and-interactive-behavior)
10. [Configuration Deployment Contract](#10-configuration-deployment-contract)
11. [Error Handling and Diagnostics](#11-error-handling-and-diagnostics)
12. [Performance Contract](#12-performance-contract)
13. [Security Contract](#13-security-contract)
14. [Validation Requirements](#14-validation-requirements)
15. [Architectural Constraints](#15-architectural-constraints)
16. [Future Configuration Decisions](#16-future-configuration-decisions)
17. [Acceptance Criteria](#17-acceptance-criteria)

---

## 1. Purpose

This contract defines how HETFS Shell Config components are organized, initialized, integrated, validated, and maintained across the five shells in scope: [Bash](https://www.gnu.org/software/bash/), [Zsh](https://www.zsh.org/), [Fish](https://fishshell.com/), [PowerShell 7+](https://github.com/PowerShell/PowerShell), and [Nushell](https://www.nushell.sh/).

Requirements are shared, but behavior stays native. Each implementation MUST use its shell's own language, runtime semantics, environment model, and initialization mechanisms.

The keywords MUST, MUST NOT, SHOULD, and MAY indicate requirement levels.

This document does not claim that any feature, deployment mechanism, or validation workflow is implemented. Implementation status comes from checked-in source and verified test results.

## 2. Configuration Principles

| Principle | Requirement |
|---|---|
| Native | No component depends on another shell's runtime or syntax. Shared requirements do not force identical structures, APIs, or loaders. |
| Explicit ownership | Every component has a defined responsibility and ownership boundary. |
| Predictable | Initialization order and dependencies are explicit. |
| Safe | No destructive operations, unexpected commands, or persistent system changes at startup. |
| Modular | Each module has a defined responsibility, context, and failure behavior. |
| Degrades gracefully | Missing or failing optional features do not block unrelated configuration. |
| Idempotent | Repeated initialization adds no duplicate `PATH` entries, hooks, widgets, or definitions. |
| Cross-platform | Platform differences are detected natively, never assumed away. |

Idempotency MUST be verified in each shell's runtime. Intended platform compatibility MUST NOT be presented as verified without evidence.

## 3. Configuration Ownership

| Category | Responsibility |
|---|---|
| Shell Config-owned | Native shell configuration maintained by this repository. |
| User-owned | Personal configuration under the user's control. |
| External tool-owned | An application's own configuration and lifecycle. |
| Platform-owned | Configuration supplied by the operating system or environment. |

Interacting with an asset does not transfer ownership of it. Ownership changes MUST be documented and reviewed before implementation.

### 3.1 Shell Config-owned

Within the repository's scope, Shell Config MAY maintain initialization components, functions, aliases, shell options, completion, key bindings, widgets, environment and prompt setup, optional integration setup, and diagnostics.

### 3.2 User-owned

Existing user configuration remains user-owned unless an explicit decision says otherwise. The project MUST NOT silently overwrite, delete, or modify it, and MUST follow the precedence policy when defining commands.

For each user file it loads, the project MUST document its location, loading order, ownership, failure behavior, and relationship to repository configuration.

### 3.3 External tools

Initializing a tool's shell integration does not transfer ownership of its configuration. For example, initializing fzf does not make its options or themes Shell Config's. Installing, updating, packaging, configuring, or replacing external applications is outside shell initialization.

### 3.4 Platform-owned

Shell Config MAY detect and adapt to platform values. It MUST NOT implicitly modify system-level configuration during startup.

## 4. Configuration Entry Points

Each shell MUST use native entry points. The project MUST document its startup files and modes, what each loads, interactive and non-interactive responsibilities, platform-specific steps, required and optional components, order, and failure behavior.

### 4.1 Shell-specific initialization

| Shell | Considerations |
|---|---|
| Bash | Login, non-login, interactive, and non-interactive startup. |
| Zsh | `.zshenv`, `.zprofile`, `.zshrc`, `.zlogin`, and their precedence. |
| Fish | Native configuration files, interactive setup, and universal variables. |
| PowerShell 7+ | Profile scopes, host-specific profiles, and execution context. |
| Nushell | Environment and configuration files, and native startup behavior. |

### 4.2 Interactive and non-interactive sessions

Prompts, key bindings, fuzzy finding, widgets, terminal behavior, completion enhancements, and plugins are interactive-only and MUST NOT load unnecessarily elsewhere. Environment setup needed by non-interactive commands MUST be kept separate.

### 4.3 Startup safety

Normal startup MUST NOT:

- Install or update software.
- Download dependencies or run remote scripts.
- Modify unrelated configuration files.
- Perform destructive filesystem operations.
- Require administrative privileges or network access.
- Depend on remote services or undocumented machine state.

### 4.4 Startup precedence

Implementations MUST respect native precedence and MUST NOT source a component through multiple entry points unnecessarily. Where several entry points are supported, document how they relate.

### 4.5 Disable controls

Each shell MAY provide a documented disable control. It MUST be checked before the affected configuration loads, use shell-appropriate mechanisms, document its scope and precedence, affect no other shell or unrelated behavior, and be covered by tests.

## 5. Configuration Module Contract

Modules are the primary unit of organization.

### 5.1 Required documentation

| Attribute | Description |
|---|---|
| Name | Logical identifier. |
| Responsibility | Primary function. |
| Target shell | Supported shell. |
| Platform support | Supported systems and environments. |
| Prerequisites | Required executables, capabilities, or configuration. |
| Dependencies | Required modules. |
| Initialization mode | Interactive, non-interactive, or both. |
| Loading conditions | When it loads. |
| Side effects | Environment or session changes. |
| Failure behavior | What happens on failure. |
| Validation | Required tests. |

This MAY live in module documentation or a shared specification. No common metadata format is required.

### 5.2 Independence

Modules MUST NOT depend on unrelated functionality, and genuine dependencies MUST be declared. For example, completion must not require the prompt, directory navigation must not require fuzzy finding, and core environment setup must not require optional tools.

### 5.3 Loading

The loader MUST use native mechanisms, load a module only when its prerequisites and context are satisfied, keep a predictable order, avoid circular dependencies and cross-shell loading, respect login and interactive boundaries, handle missing optional modules, and avoid repeated initialization.

### 5.4 Required and optional modules

Each module MUST be classified, with justification. **Required** modules establish the configuration baseline. **Optional** modules add enhancements that normal operation does not need.

### 5.5 Failure behavior

| Situation | Required behavior |
|---|---|
| Required module fails | Report it and preserve a safe shell state where possible. |
| Optional feature or integration fails | Skip it and continue. |
| Unsupported platform feature | Skip it. |
| Missing optional executable | Continue without the integration. |
| Invalid module configuration | Report it and avoid unsafe initialization. |

### 5.6 Side effects

Modules MUST document meaningful side effects, such as new functions or aliases, hooks and widgets, environment or `PATH` changes, completion providers, prompt behavior, and shell options. They MUST NOT make unexpected persistent changes.

## 6. Environment Management Contract

Environment initialization MUST follow [Environment Management](./environment-management.md).

### 6.1 Variables

Existing values MUST be preserved unless an override is documented with its purpose and precedence. Implementations MUST document the variables they introduce, use platform-appropriate values, avoid unnecessary or conflicting assignments, and never expose secrets.

### 6.2 `PATH`

`PATH` changes MUST be deterministic and use the shell's native representation. They MUST:

- Preserve existing entries and their order unless a documented policy says otherwise.
- Never silently remove user entries or add duplicates.
- Respect platform separators and check that added directories exist.
- Avoid hardcoded user-specific directories and package-manager assumptions.
- Avoid unnecessary filesystem operations.

### 6.3 Scope and preservation

Changes SHOULD be limited to the current process and its children. Persistent changes belong to a documented deployment or provisioning step, never startup.

Configuration MUST NOT unexpectedly change user variables, native environment behavior, unrelated search paths, application settings, or values that automation relies on.

Setup needed by non-interactive commands MUST NOT depend on interactive initialization.

### 6.4 Native representations

| Shell | Environment and `PATH` |
|---|---|
| Bash | Shell and exported variables; colon-delimited `PATH`. |
| Zsh | Native parameters and the tied `path` array. |
| Fish | Native variables and list-based `PATH`. |
| PowerShell 7+ | Environment provider; platform-dependent separator. |
| Nushell | Native environment model; structured `PATH`. |

No generic abstraction may obscure these differences.

## 7. Optional Integration Contract

External applications are optional. Their installation, updates, and configuration remain outside startup.

### 7.1 Definition

Each integration MUST define its executable, shells, platforms, required version or capability, initialization mechanism, execution context, ownership, disable control (if any), failure behavior, and validation.

### 7.2 Discovery and capability

Configuration MUST confirm the executable exists using native discovery, distinguishing it from aliases, functions, and built-ins where necessary. It SHOULD NOT hardcode installation paths, except for documented discovery of well-known prefixes, or repeat expensive lookups.

Presence does not imply compatibility. Where relevant, check the shell, version, options, variables, interactivity, and platform, limited to what the integration needs.

### 7.3 Initialization

Initialization MUST follow the application's documented shell integration, run only in applicable contexts, avoid unnecessary subprocesses, handle failures safely, and record success only after setup succeeds.

### 7.4 Missing tools and isolation

A missing tool is skipped without installation or unnecessary output, with diagnostics available when useful. One integration's failure MUST NOT affect others or core configuration.

### 7.5 Ownership and user configuration

Shell Config MAY manage shell-side behavior: initialization functions, required variables, completion, key bindings, prompt hooks, aliases, and functions.

Each integration MUST document the commands it defines, likely conflicts, how they are resolved, how users can disable or override it, and whether it is safe to repeat. It MUST NOT silently remove user definitions.

## 8. Functions, Aliases, and Command Overrides

### 8.1 Naming

Names SHOULD be descriptive, follow documented conventions, and avoid collisions with built-ins, system utilities, existing functions, and common applications.

### 8.2 Precedence

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` | Default. Preserve existing aliases and functions. |
| `hetfs` | HETFS definitions may replace conflicting ones. |

Invalid values MUST produce a diagnostic and fall back to `user`. The value MUST be set before modules load. Each shell implements the policy natively, without a shared alias registry or synchronization layer.

The policy covers aliases and functions only. An installed executable does not block an HETFS definition. The policy never authorizes changes to user, application, or system configuration, unrelated variables, or unmanaged files.

### 8.3 User overrides

A user-owned local file, where supported, SHOULD load after repository modules. Its location, order, and failure behavior MUST be documented. Its presence does not permit modifying it.

### 8.4 Native commands

Native commands MUST NOT be overridden without a documented purpose, behavior, portability limits, relationship to the original, ownership behavior, and tests. Prefer a distinctly named alias or function.

### 8.5 Functions and aliases

Functions SHOULD validate arguments, use native argument handling, preserve exit codes, avoid unnecessary globals, handle missing dependencies, report errors usefully, and document side effects.

Aliases are for simple substitutions. Complex behavior MUST use functions or other native constructs.

### 8.6 Completions

Use native completion mechanisms, conditional on required capabilities. A missing provider MUST NOT break startup.

## 9. Prompt and Interactive Behavior

Prompts are optional and separate from core environment setup.

### 9.1 Initialization and providers

Prompt setup MUST run only interactively, check the executable and shell capabilities, assume no particular terminal, and fail safely. Provider selection MUST be defined, and competing providers MUST NOT load without an explicit policy. If a provider fails, a usable prompt SHOULD remain.

### 9.2 Ownership

Document the native fallback, optional providers, precedence, disable and preservation controls, ownership markers, and failure behavior. A fallback MUST NOT overwrite a prompt the user chose to preserve.

### 9.3 Key bindings and terminals

Bindings MUST respect native behavior, minimize conflicts, and document intentional changes. Unsupported terminal features MUST degrade gracefully.

## 10. Configuration Deployment Contract

Deployment is separate from startup. These requirements apply when deployment is introduced; they do not mean it exists.

### 10.1 Scope

Deployment MAY manage only assets Shell Config owns. It MUST document sources, destinations, managed assets, ownership, prerequisites, conflict handling, validation, and recovery.

### 10.2 Behavior

Deployment MUST validate prerequisites, inspect existing state, detect conflicts, preserve user data, report failures, and write nowhere undeclared. Unchanged inputs MUST produce no unnecessary changes, verified by tests.

### 10.3 Conflicts

Existing configuration MUST NOT be overwritten silently. Define handling for missing, managed, unmanaged, modified, and invalid files, permission failures, and ownership conflicts.

### 10.4 Recovery

Deployment SHOULD avoid partial writes and preserve the previous valid state. Recovery MUST be documented and tested.

Startup MUST NOT perform deployment, create or replace persistent configuration files, or resolve deployment conflicts.

## 11. Error Handling and Diagnostics

Errors MUST be understandable and actionable.

### 11.1 Categories

Classify errors as initialization, prerequisite, capability, configuration, optional feature, integration, environment, deployment, or permission failures, and show whether core or optional behavior is affected.

### 11.2 Behavior

Diagnostics SHOULD name the component, explain the failure and next step, use native reporting, and expose no secrets. They MUST NOT modify the environment.

Core failures MUST be reported, never suppressed to make startup look successful. Components MUST preserve meaningful exit codes and MUST NOT change the status of unrelated operations.

### 11.3 Output

Startup SHOULD be quiet. It MUST NOT emit unexpected output that breaks scripts, command substitution, automation, remote commands, or builds.

## 12. Performance Contract

Startup SHOULD avoid repeated discovery, unnecessary processes and filesystem checks, expensive substitutions, unneeded or repeated loading, network access, and interactive work in non-interactive sessions.

Measure with the native runtime, distinguishing first and repeated, interactive and non-interactive, and with and without integrations.

Targets SHOULD be set once baselines exist. This document sets none. Changes adding startup work SHOULD include measurements, and regressions MUST be investigated before acceptance.

## 13. Security Contract

Shell configuration is executable code. These requirements apply to all five shells.

### 13.1 Commands

Commands MUST use native, safe argument handling. Untrusted input MUST NOT be evaluated, and command strings SHOULD NOT be built from it. Where an integration requires evaluating generated code, verify the executable, use the correct initialization command, and handle failures. Configuration MUST NOT execute files from untrusted directories.

### 13.2 Secrets

Configuration MUST NOT embed credentials or expose sensitive values through diagnostics, history, output, or generated files.

### 13.3 Filesystem and privileges

Validate filesystem operations, modify no undeclared paths, and create temporary files securely. Startup MUST NOT require or request elevated privileges.

Security behavior MUST be validated with native and platform-specific tooling.

## 14. Validation Requirements

Every implemented component MUST be validated for syntax, behavior, dependencies, contexts, and platforms.

### 14.1 Static validation

CI SHOULD check syntax natively.

| Shell | Validation |
|---|---|
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell 7+ | PowerShell parser |
| Nushell | Nushell parser |

Exact commands and versions MUST be documented. Static checks do not prove runtime correctness.

### 14.2 Coverage

| Area | Tests SHOULD verify |
|---|---|
| Modules | Behavior, detection, missing tools, conditions, isolation, idempotency, ownership, reporting. |
| Startup | Login and non-login, interactive and non-interactive, scripts, and remote commands as applicable. |
| Integrations | Discovery, versions, initialization, failures, contexts, conflicts, isolation. |
| Environment | Preservation, `PATH` order and duplicates, platform paths, native representations. |
| Deployment | Idempotency, existing files, ownership, conflicts, permissions, atomicity, recovery. |

Tests MUST NOT require every optional application or depend on machine-specific paths. Missing and incompatible tools SHOULD be tested explicitly.

### 14.3 Platforms

Claimed platforms MUST be validated. Linux, macOS, native Windows, WSL, MSYS2, and Git Bash are separate targets. Each shell and platform pair needs a support classification and evidence.

### 14.4 Regressions and evidence

Fixes SHOULD include regression tests. A test MUST NOT be called passing unless run and recorded, with shell version, environment, command, exit status, summary, skips, and limitations. A skip is not a pass.

## 15. Architectural Constraints

1. The five shells remain the 
