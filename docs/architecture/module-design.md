# Module Design

**Native modules. Explicit dependencies. Independent initialization.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Document | Module Design |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Design Principles](#2-design-principles)
3. [Module Architecture](#3-module-architecture)
4. [Repository Organization](#4-repository-organization)
5. [Module Naming](#5-module-naming)
6. [Module Contract](#6-module-contract)
7. [Module Loading](#7-module-loading)
8. [Execution Context](#8-execution-context)
9. [Environment and PATH Modules](#9-environment-and-path-modules)
10. [External Tool Integrations](#10-external-tool-integrations)
11. [Functions, Aliases, and Completions](#11-functions-aliases-and-completions)
12. [Prompt and Interactive Modules](#12-prompt-and-interactive-modules)
13. [Configuration Ownership and Precedence](#13-configuration-ownership-and-precedence)
14. [Idempotency and State Management](#14-idempotency-and-state-management)
15. [Failure Handling and Diagnostics](#15-failure-handling-and-diagnostics)
16. [Performance Requirements](#16-performance-requirements)
17. [Security Requirements](#17-security-requirements)
18. [Testing and Validation](#18-testing-and-validation)
19. [Documentation Requirements](#19-documentation-requirements)
20. [Architectural Constraints](#20-architectural-constraints)
21. [Acceptance Criteria](#21-acceptance-criteria)
22. [Related Documents](#22-related-documents)

---

## 1. Purpose

This document defines how shell functionality is organized into modules, initialized, validated, and maintained across Bash, Zsh, Fish, PowerShell 7+, and Nushell.

Principles are shared, but each shell uses its native language, runtime, and loading mechanisms. These are requirements, not a claim that every module or directory exists.

## 2. Design Principles

| Principle | Requirement |
|---|---|
| Native | No generic abstraction that makes a shell harder to understand, debug, or validate. |
| Single responsibility | One primary purpose per module. Do not merge unrelated concerns to reduce file count. |
| Explicit dependencies | No reliance on undocumented order, hidden global state, or unrelated side effects. |
| Optional integrations | External applications are optional unless an approved decision says otherwise. |
| Predictable | Repeated initialization adds no duplicate entries, hooks, or definitions, and leaves command resolution unchanged. |
| Testable | Syntax and basic behavior can be checked without loading everything. |
| Owned | Each module has a boundary and manages no operating system, package, or application configuration. |

Initialization configures the current session. It MUST NOT install or update software, download files, run remote scripts, clone repositories, perform destructive operations, unexpectedly change persistent settings, or create persistent files beyond shell-managed history and caches.

## 3. Module Architecture

These categories are roles, not required directories.

| Category | Purpose | Key rule |
|---|---|---|
| Core | Environment, `PATH`, detection, required options, shared utilities | No optional application dependencies |
| Feature | Navigation, search, Git, Docker, and workflow helpers | Verify prerequisites and add no unrelated dependencies |
| Integration | Connect to external tools | Isolated from core and each other |
| Platform | Operating system or environment behavior | Kept apart from portable code |
| Diagnostic | Status and troubleshooting | Never silently changes the environment |
| Validation | Syntax, module, integration, and regression tests | No generic layer hiding shell behavior |

A core failure SHOULD be distinguishable from an optional one.

### 3.1 Integrations

Examples include `fzf`, `starship`, `zoxide`, `direnv`, `yazi`, and `eza`. None is a required dependency. See section 10.

### 3.2 Platforms

Native Windows PowerShell 7+, PowerShell on Linux, WSL, MSYS2, and Git Bash are not interchangeable. Use documented capability checks, not operating system names alone.

## 4. Repository Organization

### 4.1 Layout

```text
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
└── scripts/
```

This is a logical layout, not a list of what exists. Each shell directory holds only code that runs in that shell's supported runtime. Equivalent capabilities need not share structure.

### 4.2 Shared resources

Documentation, CI, tooling, validation metadata, and contribution guidelines MAY be shared. They MUST NOT hold executable shell code in a generic or ambiguous format.

### 4.3 Tests

Tests follow the implementation layout and name the shell and environment they cover. Cross-shell tests check shared requirements without assuming identical behavior.

### 4.4 Boundaries

No implementation loads another shell's files or depends on its runtime.

## 5. Module Naming

Use descriptive lowercase names, with hyphens where the shell allows, such as `environment`, `path`, `git`, `completion`, or `diagnostics`. Names describe responsibility, not implementation.

| Shell | Extension |
|---|---|
| Bash | `.bash` or `.sh` |
| Zsh | `.zsh` |
| Fish | `.fish` |
| PowerShell 7+ | `.ps1` (scripts), `.psm1` (modules) |
| Nushell | `.nu` |

A shared logical name does not imply identical files or APIs. Fish autoloaded function files must match their function names.

## 6. Module Contract

Each module SHOULD document the following. No common metadata format is required.

| Attribute | Description |
|---|---|
| Name and shell | Logical name and target |
| Purpose | Primary responsibility |
| Dependencies | Required and optional capabilities, executables, modules |
| Loading condition | When it initializes |
| Execution context | Interactive, login, or other |
| Platforms | Supported systems and environments |
| Side effects | `PATH`, variables, functions, aliases, completion, prompt, hooks, widgets |
| Failure behavior | What happens on failure |
| Disable control | User-facing switch, if any |
| Validation | Required checks |

Split a module when it gains unrelated duties or becomes hard to test. Required dependencies MUST be justified, and a missing optional one affects only its module. Avoid persistent changes, and distinguish them from session changes.

## 7. Module Loading

### 7.1 Logical sequence

1. Determine shell and context.
2. Detect platform capabilities.
3. Initialize essential environment.
4. Configure search paths.
5. Load required core behavior.
6. Load eligible features.
7. Initialize available integrations.
8. Configure interactive behavior.
9. Expose diagnostics.

This shows dependencies. Actual order follows each shell's [Startup Lifecycle](./startup-lifecycle.md), and some integrations have their own ordering needs.

### 7.2 Dependencies

A module MUST NOT load before its dependencies, and required order MUST be documented. Redesign circular dependencies. Do not load a module only for its side effects.

### 7.3 Conditions

Conditions include shell, platform, interactive and login context, executables, capabilities, user settings, and enable or disable flags. A file's existence alone is not a reason to load it.

### 7.4 Failure isolation

Optional failures MUST NOT block unrelated modules. Keep useful diagnostics and meaningful exit statuses.

### 7.5 Native mechanisms

| Shell | Mechanisms |
|---|---|
| Bash and Zsh | `source` or `.` |
| Fish | `source` and function autoloading |
| PowerShell 7+ | Dot-sourcing and `Import-Module` |
| Nushell | `source` and `use` |

Their semantics differ. No shared loader is required.

## 8. Execution Context

### 8.1 Interactive

Prompts, completion, bindings, navigation, search, aliases, widgets, and plugins load only interactively, when capabilities allow.

### 8.2 Non-interactive

Load only what execution needs, with no expensive integrations. Emit no unexpected output that could break scripts, command substitution, automation, remote commands, or builds.

### 8.3 Login

Document login behavior for each shell, respect native startup, and avoid initializing twice when files are chained.

### 8.4 Validation

Cover interactive and non-interactive, login and non-login, script, and remote execution where each applies.

## 9. Environment and PATH Modules

Keep environment setup separate from interactive features. See [Environment Management](./environment-management.md).

### 9.1 Variables

Use native semantics and platform-appropriate values. Preserve user values unless a policy says otherwise, expose no secrets, make no persistent system changes, and document non-obvious variables.

### 9.2 PATH

Modules SHOULD check that directories exist, avoid duplicates, preserve entries and order unless policy says otherwise, follow platform conventions, and avoid machine-specific paths and package-manager assumptions. Use each shell's native representation.

### 9.3 Initialization and ownership

Set variables only in contexts that need them. Scripts MUST NOT depend on interactive setup. Shell Config manages session values only, not operating system, package, or application configuration.

## 10. External Tool Integrations

See [External Tool Integration](./external-tool-integration.md).

### 10.1 Detection

Use native discovery, distinguishing executables from functions, aliases, and built-ins where it matters. Also check, only as far as needed, shell support, version, options, variables, interactivity, and platform.

### 10.2 Initialization

Use the application's official shell initialization where available, and do not reproduce its internals without a documented reason. Run only in applicable contexts. When evaluating generated code, verify the executable and command and never treat partial initialization as success.

### 10.3 Ownership

Shell Config owns shell-side setup only, such as initializing `zoxide`, configuring `fzf` bindings, or starting `starship`. It may set related variables, functions, completions, bindings, and hooks. It does not install, update, or configure the applications, and preserves user settings.

### 10.4 Missing and failing tools

Skip missing tools without installing them, and continue startup. Report failures usefully when appropriate. An integration failure MUST NOT break or silently disable unrelated modules, unless an approved decision makes that capability required.

## 11. Functions, Aliases, and Completions

### 11.1 Functions

Give each a clear purpose, native argument handling, meaningful exit codes, useful errors, and documented non-obvious behavior. Avoid unexpected global changes and unjustified shadowing of native commands.

### 11.2 Aliases

Use aliases for simple substitutions and functions for complex behavior. Avoid unnecessary overrides of common commands.

### 11.3 Completions

Use native mechanisms, conditional on required capabilities, separate from unrelated interactive setup. A missing provider MUST NOT break startup.

## 12. Prompt and Interactive Modules

Keep prompts apart from environment setup. Initialize only interactively, detect the selected provider, respect native prompt behavior, and keep a usable fallback. Competing providers MUST NOT load without an explicit policy. A missing enhancement never prevents a usable command line.

## 13. Configuration Ownership and Precedence

Follow the [Configuration Contract](./configuration-contract.md).

### 13.1 Ownership

| Category | Covers |
|---|---|
| Shell Config | Repository functions, aliases, integrations, behavior |
| User | Personal definitions, preferences, unmanaged files |
| External tool | Application configuration and lifecycle |
| Platform | Operating system and environment |

Interaction does not transfer ownership.

### 13.2 Precedence

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` | Default. Preserve existing aliases and functions. |
| `hetfs` | HETFS definitions take precedence. |

Set it before modules load. Invalid values warn and fall back to `user`. An installed executable does not block a definition. The policy never authorizes changes to user files or application or platform configuration.

### 13.3 Native implementation

No shared alias or function registry, synchronization layer, command-definition engine, or shared executable abstraction.

### 13.4 User overrides

A supported local file SHOULD load after repository modules, with documented location and order. Do not claim support a shell has not implemented and tested, and never create user files at startup.

## 14. Idempotency and State Management

Repeated initialization SHOULD NOT duplicate `PATH` entries or handlers, redefine conflicting commands, repeat expensive setup, create persistent files, or accumulate state. Use simple native guards, keep state narrowly scoped, and share no state across shells. A marker records success only.

## 15. Failure Handling and Diagnostics

Distinguish core, feature, integration, missing executable, capability, configuration, platform, and permission failures.

Never suppress core failures to make startup look successful, or change unrelated exit statuses. Diagnostics SHOULD name the module, explain the failure and its impact, suggest a fix, use native reporting, and expose no secrets. Startup stays quiet, especially non-interactively.

## 16. Performance Requirements

Avoid network access, package queries, expensive scans, unnecessary subprocesses, and repeated checks. Load integrations conditionally, defer nonessential work where supported, and keep non-interactive startup minimal.

Measure natively: first and repeated, interactive and non-interactive, with and without integrations. Set targets only after baselines exist. This document sets none.

## 17. Security Requirements

Modules MUST NOT evaluate untrusted input, run remote scripts, expose credentials, escalate privileges, perform destructive operations, build commands unsafely, or execute files from untrusted directories.

They MUST validate external input, handle temporary files securely, respect permissions, and preserve user configuration. Treat variables, paths, command output, and external configuration as potentially untrusted. Verify security behavior with native tools.

## 18. Testing and Validation

### 18.1 Static checks

CI SHOULD check syntax natively. Document exact commands and versions.

| Shell | Check |
|---|---|
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell 7+ | PowerShell parser |
| Nushell | Nushell parser |

Static checks do not prove runtime correctness.

### 18.2 Tests

| Type | Verify |
|---|---|
| Module | Behavior, detection, conditions, isolation, idempotency, precedence, platforms, non-interactive safety, environment, reporting |
| Integration | Entry points, tools, missing and incompatible versions |
| Regression | Fixed startup, loading, environment, and integration failures |

Not every runner needs every application. Distinguish Shell Config failures from application failures.

### 18.3 Platforms and evidence

Validate claimed platforms, treating Linux, macOS, native Windows, WSL, MSYS2, and Git Bash separately.

A test passes only if it ran. Record shell, environment, command, exit status, summary, skips, and limitations. Report static, runtime, and platform results separately.

## 19. Documentation Requirements

Significant modules SHOULD document purpose, shells, dependencies, conditions, contexts, behavior, ownership, side effects, disable controls, failures, security, and validation, marking optional functionality.

Keep documentation consistent with the code, update it with behavior changes, and never describe proposals as implemented.

## 20. Architectural Constraints

1. The five shells are the scope, each with native, independent implementations.
2. Optional integrations stay isolated from core.
3. Startup never installs, updates, clones, or downloads.
4. Non-interactive shells load no unnecessary interactive features.
5. Tool configuration stays outside ownership, apart from shell-side setup.
6. Platform code stays separate where practical.
7. Dependencies and loading conditions are explicit.
8. Initialization avoids persistent changes and duplicate state.
9. User definitions are preserved by default, and HETFS precedence is explicit and native.
10. Validation uses native runtimes.
11. Proposals are not presented as implemented.

## 21. Acceptance Criteria

- [ ] Shell boundaries and directory organization are defined.
- [ ] Module roles, responsibilities, dependencies, and loading conditions are explicit.
- [ ] Interactive, non-interactive, and login behavior is defined.
- [ ] Environment and `PATH` responsibilities are defined.
- [ ] Integrations are optional and isolated.
- [ ] Failure handling, ownership, precedence, and idempotency are established.
- [ ] Security and performance requirements are documented.
- [ ] Validation covers all five shells.
- [ ] Related documents agree.

Readiness does not mean anything is implemented or validated.

## 22. Related Documents

- [Architecture Overview](./overview.md)
- [System Architecture](./architecture.md)
- [Repository Boundaries](./repository-boundaries.md)
- [Configuration Contract](./configuration-contract.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-support.md)
- [Environment Management](./environment-management.md)
- [External Tool Integration](./external-tool-integration.md)

---

<div align="center">

**HETFS LTD. — Code for a Brighter Future**

*Familiar workflows. Native shells. Across platforms.*

</div>
