# External Tool Integration

**Optional integrations. Native initialization. Independent failure handling.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Document | External Tool Integration |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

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

Integrations use each shell's native mechanisms, without making Shell Config responsible for the applications themselves. These are requirements, not a claim that any integration is implemented or validated.

## 2. Scope

**In scope:** discovery, version and capability checks, initialization, aliases, functions, justified wrappers, completion, prompt and interactive enhancements, graceful failure, diagnostics, and context-aware loading.

**Out of scope:** installing, updating, removing, or packaging applications; package and dependency management; native application configuration and plugins; terminal emulators; dotfile deployment; and operating system provisioning.

Shell Config owns only the code connecting a shell to an application. Initializing `zoxide` does not transfer ownership of its executable, configuration, or updates.

## 3. Architectural Principles

| Principle | Requirement |
|---|---|
| Optional | Integrations are optional unless an explicit decision says otherwise. |
| Native | Use documented shell and application interfaces. Consistency does not require identical mechanisms. |
| Independent | Each integration loads and disables on its own, and depends on others only when technically necessary. |
| Capability-based | An executable's presence does not prove compatibility. |
| Graceful | A missing tool never blocks startup or triggers installation. |
| Lightweight | Avoid unnecessary processes, checks, scans, network access, and blocking work. |
| Consistent environment | Use the established environment without rebuilding `PATH`. |
| Owned | Never silently replace user definitions or application configuration. |

## 4. Supported Shells and Platforms

| Shell | Native mechanisms |
|---|---|
| Bash | Functions, aliases, completion |
| Zsh | Functions, aliases, completion, hooks |
| Fish | Functions, abbreviations, completions, events |
| PowerShell 7+ | Functions, aliases, argument completers |
| Nushell | Commands, aliases, completions, environment configuration |

Each integration declares its shells and platforms. Support in one shell implies nothing about another, and upstream application support does not establish HETFS support. Windows PowerShell 5.1 is out of scope.

Linux, macOS, native Windows, WSL, MSYS2, and Git Bash are distinct targets. See [Shell and Platform Support](./shell-support.md).

## 5. Integration Architecture

### 5.1 Lifecycle

```mermaid
flowchart TD
    A["Shell startup"] --> B{"Context applicable?"}
    B -->|No| Z["Skip"]
    B -->|Yes| C{"Enabled?"}
    C -->|No| Z
    C -->|Yes| D{"Executable found?"}
    D -->|No| Z
    D -->|Yes| E{"Compatible?"}
    E -->|No| Z
    E -->|Yes| F["Initialize"]
    F --> G{"Succeeded?"}
    G -->|No| H["Report failure"]
    G -->|Yes| I["Register optional features"]
    I --> J["Record success"]
```

This is a logical model, not a shared loader. An integration MAY omit stages that do not apply.

### 5.2 No shared runtime

No cross-shell registry, alias registry, initialization engine, state service, or synchronization layer. Common requirements belong in documentation and tests.

### 5.3 Dependencies

Document genuine dependencies and their order. Avoid circular dependencies.

## 6. Integration Contract

### 6.1 Required documentation

| Field | Description |
|---|---|
| Name and application | Identifier and executable |
| Purpose | Why it exists |
| Shells and platforms | Targets and validated environments |
| Contexts | Login, interactive, non-interactive |
| Requirements | Executables, versions, capabilities, variables, `PATH` entries |
| Initialization | Supported mechanism |
| Features | Functions, aliases, completion, hooks, prompt |
| Controls | How to disable it |
| Ownership | Owner of native configuration |
| Failure behavior | What happens on failure |
| Validation and status | Tests, limitations, compatibility status |

### 6.2 Requirements

Every integration MUST use documented interfaces, verify executables before use, assume no installation location, respect shell, platform, and context, change nothing unrelated, preserve user configuration, use no network at startup, and install nothing.

It follows [Environment Management](./environment-management.md): never replace `PATH`, add duplicates, overwrite user values without policy, or create directories.

## 7. Executable Discovery

### 7.1 Native discovery

| Shell | Find an external executable with |
|---|---|
| Bash | `type -P` |
| Zsh | `whence -p` or `$commands` |
| Fish | `command -q` |
| PowerShell 7+ | `Get-Command -CommandType Application` |
| Nushell | `which`, filtering for external commands |

General lookups such as `command -v` or `type -q` can also match aliases, functions, or built-ins.

### 7.2 Identity and paths

A matching name does not prove it is the expected application. Where trust matters, check the resolved path. Account for platform names and extensions, `PATH` order, user and system locations, WSL and MSYS2 behavior, and earlier `PATH` changes. Do not alter `PATH` to work around a faulty installation.

### 7.3 Failure and performance

Skip missing tools quietly, with diagnostics on request. Look up only applicable, enabled integrations. Any caching stays local to the shell.

## 8. Version and Capability Detection

Check versions only when behavior depends on them, using documented interfaces and reliable comparison that tolerates unexpected output. Prefer testing the needed feature over a version threshold, with no network or installation.

Define behavior for unsupported or unknown versions, normally skipping the affected feature.

| Classification | Meaning |
|---|---|
| Supported | Implemented and validated for the declared environment. |
| Partially supported | Some features or environments remain incomplete. |
| Unsupported | Unavailable or out of scope. |

**Pending validation** is a tracking state, not a classification. Evaluate each combination of shell, system, environment, feature, and application version.

## 9. Execution Context

| Feature | Loads in |
|---|---|
| Required variables | Contexts that need them |
| Aliases, widgets, key bindings, fuzzy selection | Interactive |
| Completion | Interactive, where supported |
| Prompt and terminal features | Interactive with required capabilities |

Non-interactive setup is limited to what scripts and child processes need, with no prompts, banners, or output. Document login behavior and avoid initializing twice.

## 10. Shell-Specific Integration

| Shell | Requirements |
|---|---|
| Bash | Bash 4.4+ syntax, interactive guards, no unconditional external commands. |
| Zsh | Respect startup order, avoid repeated completion setup, no Bash-specific scripts. |
| Fish | Native syntax and scopes, no duplicate event handlers, `status is-interactive` guards. |
| PowerShell 7+ | Native APIs, no profile writes, no stray pipeline output, respect profile contexts. |
| Nushell | Native data structures and environment scoping, no POSIX assumptions, preserve pipelines. |

All preserve existing user definitions. PowerShell profile ownership remains with [pwsh-config](https://github.com/hetfs/pwsh-config). Nushell resolves `source` paths at parse time, so optional generated files need a design that handles their absence.

## 11. Integration Categories

| Category | Examples |
|---|---|
| Command-line utilities | `bat`, `eza`, `fd`, `ripgrep` |
| Navigation | `zoxide` |
| Interactive selection | `fzf` |
| Project environments | `direnv` |
| Prompt | `starship` |
| File management | `yazi` |

These are examples, not approved or required dependencies.

## 12. Configuration Ownership

Application files, themes, bindings, plugins, and completion definitions remain owned by the application or user. Shell Config MUST NOT deploy competing copies, overwrite them, or silently create them.

Use documented discovery for configuration paths, never invented ones. A custom path requires a documented reason, owner, opt-out, preservation of existing settings, and effects on other processes. Set application variables only when needed, preserving user values unless a documented rule applies.

## 13. Functions, Aliases, and Wrappers

Use aliases for simple substitutions and functions for arguments, conditions, or shell-specific behavior.

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` | Default. Preserve existing aliases and functions. |
| `hetfs` | HETFS definitions replace conflicting ones. |

Set it before modules load. Invalid values warn and fall back to `user`. An installed executable does not block a definition. See the [Configuration Contract](./configuration-contract.md).

Do not override native commands without documented purpose and tests. Wrappers MUST forward arguments and streams, preserve exit status, handle missing tools, and never report failure as success.

Where a shell supports a local override file, load it after HETFS modules and document it. Claim only what is implemented and tested.

## 14. Completion Integration

Use native mechanisms and documented application interfaces. Declare support per shell, avoid duplicate registration and startup cost, respect existing completion settings, and test completion separately. A completion failure never stops the tool itself from working.

## 15. Prompt Integration

Initialize only interactively, once, through the documented hook. Define provider selection, and never run competing providers without a validated policy. Preserve the user's chosen prompt, keep a native fallback, avoid unnecessary refresh work, and leave themes and settings to the application's owner.

## 16. Disable Controls

Each integration MUST have a documented, tested control, checked before initialization and affecting nothing else. Name them consistently, for example:

```bash
HETFS_BASH_DISABLE_FZF=1
HETFS_ZSH_DISABLE_FZF=1
```

These are illustrative. Document the actual names. A shell-wide disable control is documented separately and changes no user configuration.

## 17. Initialization and Idempotency

Initialize only after context, enablement, executable, and capability checks.

For generated shell code, verify the executable, use the documented command, capture output, check for failure before evaluating, and never evaluate untrusted or network content. A matching name alone does not make output trustworthy.

Record success only after setup completes. Do not claim rollback unless implemented and tested, and document possible partial state. Repeated runs MUST NOT duplicate hooks, completions, or `PATH` entries. Startup creates no persistent files beyond shell-managed history and caches.

## 18. Failure Handling

| Condition | Behavior |
|---|---|
| Missing executable | Skip, with no installation or `PATH` workaround. |
| Unsupported version | Skip unsupported features, and report when useful. |
| Missing capability | Skip only the features that depend on it. |
| Initialization failure | Report, do not mark successful, and continue. |

Optional failures never stop the shell or other integrations, and are distinct from core failures.

## 19. Performance Requirements

Follow [Startup Lifecycle](./startup-lifecycle.md). Avoid repeated checks and processes, use lazy loading where it measurably helps, and keep non-interactive setup minimal.

Startup emits no banners, debug messages, progress, unhandled errors, or stray PowerShell output. Measure first and repeated, interactive and non-interactive, with and without tools. Set targets after baselines exist.

## 20. Security Requirements

Shell Config MUST NOT download or run remote code, install software, evaluate untrusted input, execute content from untrusted paths, expose secrets, change system configuration, require administrative privileges, add untrusted directories to privileged paths, or overwrite user configuration. Persistent file changes need a separately approved design.

## 21. Platform Compatibility

| Environment | Considerations |
|---|---|
| Linux | Resolution, permissions, integration files |
| macOS | Installation paths and startup behavior |
| Windows | Extensions, PowerShell discovery, process behavior |
| WSL | Linux behavior, Windows interoperability, `PATH` |
| MSYS2 | POSIX layer and executable resolution |
| Git Bash | Bash compatibility with Windows executables |

Each integration declares where it was tested.

## 22. Testing and Validation

### 22.1 Static checks

Use `bash -n`, `zsh -n`, `fish --no-execute`, and the PowerShell and Nushell parsers, verified against minimum versions. Passing them does not prove the integration works.

### 22.2 Scenarios

Test tool available, missing, incompatible, and disabled; login, interactive, and non-interactive runs; user command conflicts; missing completion or variables; unexpected output; partial failure; and repeated initialization.

### 22.3 Regressions and isolation

Confirm native commands and other integrations still work, nothing is installed or downloaded, and user configuration is unchanged. Use temporary environments and fake executables, never the developer's real configuration.

### 22.4 Evidence

Record shell, system, environment, feature, application version, tests, limitations, and date.

## 23. Diagnostics

Offer an explicit way to inspect identifier, shell, platform, context, executable and path, version, capabilities, compatibility, and failure reason, without secrets. Normal startup stays quiet.

| State | Meaning |
|---|---|
| Disabled | Turned off by the user |
| Unavailable | Executable missing |
| Incompatible | Version or capability missing |
| Skipped | Context does not apply |
| Failed | Initialization unsuccessful |
| Initialized | Completed successfully |

## 24. Architectural Constraints

1. Tools are optional, and Shell Config never installs, updates, or removes them.
2. Native application configuration stays outside ownership.
3. Integrations declare shells and platforms and use native, documented interfaces.
4. Failures are isolated, and startup stays quiet.
5. Interactive features do not load non-interactively.
6. User definitions follow the precedence policy.
7. Initialization is idempotent, and success markers mean success.
8. Startup deploys nothing.
9. No shared cross-shell runtime.
10. Compatibility claims require evidence.

## 25. Acceptance Criteria

- [ ] Integration boundaries and ownership are defined for all five shells.
- [ ] Discovery and capability checks are specified.
- [ ] Missing tools and failures are handled and isolated.
- [ ] Each integration can be disabled.
- [ ] Execution contexts, completion, and prompts are documented.
- [ ] Precedence, environment, and startup rules match related documents.
- [ ] Security requirements are testable.
- [ ] Diagnostic states are distinguished.
- [ ] Claims require validation evidence.

## 26. References

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell Documentation](https://learn.microsoft.com/powershell/)
- [Nushell Book](https://www.nushell.sh/book/)

### Related documents

- [Architecture Overview](./overview.md)
- [System Architecture](./architecture.md)
- [Shell and Platform Support](./shell-support.md)
- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [Repository Boundaries](./repository-boundaries.md)
- [Module Design](./module-design.md)
- [Startup Lifecycle](./startup-lifecycle.md)

---

<div align="center">

**HETFS LTD. — Code for a Brighter Future**

*Familiar workflows. Native shells. Across platforms.*

</div>
