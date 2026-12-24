# Startup Lifecycle

**Predictable initialization. Native startup behavior. Safe execution.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.2 |
| Last updated | 2026-12-24 |

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Startup Design Principles](#2-startup-design-principles)
3. [Execution Contexts](#3-execution-contexts)
4. [Logical Startup Lifecycle](#4-logical-startup-lifecycle)
5. [Bash Startup Lifecycle](#5-bash-startup-lifecycle)
6. [Zsh Startup Lifecycle](#6-zsh-startup-lifecycle)
7. [Fish Startup Lifecycle](#7-fish-startup-lifecycle)
8. [PowerShell 7+ Startup Lifecycle](#8-powershell-7-startup-lifecycle)
9. [Nushell Startup Lifecycle](#9-nushell-startup-lifecycle)
10. [Environment and PATH Initialization](#10-environment-and-path-initialization)
11. [Interactive Initialization](#11-interactive-initialization)
12. [Optional Integration Initialization](#12-optional-integration-initialization)
13. [Startup Safety](#13-startup-safety)
14. [Startup Performance](#14-startup-performance)
15. [Error Handling and Diagnostics](#15-error-handling-and-diagnostics)
16. [Validation Requirements](#16-validation-requirements)
17. [Architectural Constraints](#17-architectural-constraints)
18. [Outstanding Decisions](#18-outstanding-decisions)
19. [Acceptance Criteria](#19-acceptance-criteria)
20. [References](#20-references)

---

## 1. Purpose

This document defines startup and initialization requirements for HETFS Shell Config across [Bash](https://www.gnu.org/software/bash/), [Zsh](https://www.zsh.org/), [Fish](https://fishshell.com/), [PowerShell 7+](https://github.com/PowerShell/PowerShell), and [Nushell](https://www.nushell.sh/).

It covers startup files and order, execution contexts, environment and `PATH` boundaries, interactive and optional initialization, safety, performance, errors, and validation.

The goal is predictable startup that does not interfere with native behavior, automation, or user-owned configuration. These are requirements, not a claim that every integration or deployment mechanism exists.

## 2. Startup Design Principles

| Principle | Requirement |
|---|---|
| Native | Respect each shell's paths, file precedence, environment model, and host differences. No forced common file structure. |
| Separated | Keep environment setup apart from interactive features. |
| User-controlled | Never silently change persistent user or system configuration. |
| Lightweight | Minimize processes, scans, repeated discovery, package queries, and redundant work. |
| Independent | No shell depends on another's runtime, syntax, or files. |
| Deployment-free | Startup only loads configuration already in place. It never clones, downloads, provisions, or deploys. |

User files follow the [Configuration Contract](./configuration-contract.md).

## 3. Execution Contexts

| Context | Meaning | Typical work |
|---|---|---|
| Login | Part of a login session, or explicitly invoked as login | Session environment, user search paths, platform login behavior |
| Interactive | Used directly at a command line | Prompt, completion, bindings, aliases, integrations |
| Non-interactive | Scripts, CI, command substitution, subprocesses, remote commands | Only what commands need |

Login and interactive are independent properties, so all four combinations can occur. Detect them natively, and never infer one from the other.

Non-interactive startup MUST NOT emit output that could break scripts, pipelines, builds, or machine-readable data.

### 3.1 Remote execution

SSH commands, PowerShell remoting, and automation runners may load different files. Do not assume a terminal, a local profile, loaded user files, or inherited variables, and never require input.

## 4. Logical Startup Lifecycle

```mermaid
flowchart TD
    A["Shell process starts"] --> B["Native startup processing"]
    B --> C["Detect execution context"]
    C --> D["Initialize environment"]
    D --> E["Configure approved PATH entries"]
    E --> F["Load required core configuration"]
    F --> G{"Interactive?"}
    G -->|Yes| H["Load interactive configuration"]
    H --> I["Initialize available integrations"]
    G -->|No| J["Skip interactive configuration"]
    I --> K["Shell ready"]
    J --> K
```

This shows dependencies, not a shared loader or identical files. System and user processing may occur before or after repository configuration.

Each implementation MUST document its actual order and dependencies. Optional failures MUST NOT block unrelated configuration, required failures MUST be reported, and the shell stays usable where possible.

## 5. Bash Startup Lifecycle

Bash 4.4 or newer is required.

### 5.1 Files

| File | Read when |
|---|---|
| `/etc/profile` | Login |
| `~/.bash_profile`, `~/.bash_login`, `~/.profile` | Login: only the first one found |
| `~/.bashrc` | Interactive non-login |
| File named by `BASH_ENV` | Non-interactive, if set |
| `~/.bash_logout` | Login shell exit |

Some distributions also read a system `bashrc`. A login file often sources `~/.bashrc`, but Shell Config MUST NOT assume it does.

### 5.2 Special cases

- A non-interactive shell started by a remote daemon may read `~/.bashrc`.
- POSIX mode and invocation as `sh` change which files load.
- `--login`, `--noprofile`, and `--norc` alter processing.

`.bashrc` MUST therefore guard interactive work and stay silent in non-interactive use.

### 5.3 Responsibilities

| Boundary | Shell Config |
|---|---|
| Login | Approved login environment only |
| Interactive | Functions, aliases, completion, prompt, integrations |
| Non-interactive | Only explicitly required, lightweight behavior |
| Logout | None by default |

Preserve existing login configuration and claim no system files.

Reference: [Bash Startup Files](https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html).

## 6. Zsh Startup Lifecycle

### 6.1 Order

| Order | Files | When | Shell Config |
|---|---|---|---|
| 1 | `/etc/zshenv`, `.zshenv` | Normally always | Minimal environment |
| 2 | `/etc/zprofile`, `.zprofile` | Login | Approved login behavior |
| 3 | `/etc/zshrc`, `.zshrc` | Interactive | Interactive configuration |
| 4 | `/etc/zlogin`, `.zlogin` | Login | None by default |
| Exit | `.zlogout`, `/etc/zlogout` | Login shell exit | None by default |

User files come from `ZDOTDIR`, which defaults to the home directory. If `~/.zshenv` sets it, that first file is still read from home. System file locations vary.

### 6.2 Rules

- `.zshenv` affects scripts, so it MUST NOT contain prompts, bindings, completion enhancements, terminal commands, or expensive integrations.
- `.zshrc` may initialize completion, bindings, prompt, navigation, search, functions, aliases, and plugins.
- `.zlogin` runs after `.zshrc` and is not a replacement for it.
- Do not change `RCS` or `GLOBAL_RCS` without a documented need.

Reference: [Zsh Startup Files](https://zsh.sourceforge.io/Doc/Release/Files.html).

## 7. Fish Startup Lifecycle

### 7.1 Order

1. `conf.d/` snippets from user, system, and vendor directories.
2. System `config.fish`.
3. User `config.fish`.

Functions in `functions/` autoload when first called. User paths follow `XDG_CONFIG_HOME`, and system locations vary. Verify behavior on the minimum supported version.

### 7.2 Context

Configuration loads in non-interactive shells too:

```fish
if status is-interactive
    # prompt, bindings, widgets, integrations
end

if status is-login
    # login-specific settings
end
```

### 7.3 Responsibilities

Use `config.fish` for main integration, `conf.d/` for small snippets that are explicitly deployed, and `functions/` for autoloading instead of eager loading. Shell Config claims no system or vendor directories.

Reference: [Fish Configuration Files](https://fishshell.com/docs/current/language.html#configuration).

## 8. PowerShell 7+ Startup Lifecycle

Profile management and deployment belong to [pwsh-config](https://github.com/hetfs/pwsh-config).

### 8.1 Profile order

1. `$PROFILE.AllUsersAllHosts`
2. `$PROFILE.AllUsersCurrentHost`
3. `$PROFILE.CurrentUserAllHosts`
4. `$PROFILE.CurrentUserCurrentHost`

Paths vary by platform, installation, and host.

### 8.2 Ownership

Shell Config MUST NOT replace profiles, create competing entry points, deploy profiles, or load them in undocumented ways. Integration requires a documented cross-project contract.

### 8.3 Execution context

`-NoProfile` disables profiles. `-NonInteractive` changes prompting but does not by itself stop profiles from loading. Integration code MUST NOT assume a terminal, and MUST use tested checks for host capabilities, redirected input or output, invocation mode, and remoting.

Remote sessions do not necessarily load local or interactive profiles.

### 8.4 Execution policy

Policy can prevent profiles from running on Windows. Startup MUST NOT change it.

Reference: [about_Profiles](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles).

## 9. Nushell Startup Lifecycle

### 9.1 Files

| File or location | Responsibility |
|---|---|
| `env.nu` | Environment: variables, search paths, platform settings |
| `config.nu` | Commands, aliases, bindings, completion, prompt, options |
| Autoload directories | Modular user configuration; vendor files are not owned |
| `login.nu` | Login-specific behavior |

`env.nu` loads before `config.nu`. The position of autoload and login files, and what script or `-c` runs load, depend on version and options. Verify on the minimum version and respect options that disable or replace files.

### 9.2 Rules

- Guard interactive behavior with `$nu.is-interactive`, and use `$nu.is-login` for login checks.
- `source` paths are resolved at parse time, so a runtime check cannot make a missing file safe. Design optional integrations around this.
- Startup MUST NOT generate integration files.
- Preserve existing environment values unless an override is documented.

Reference: [Nushell Configuration](https://www.nushell.sh/book/configuration.html).

## 10. Environment and PATH Initialization

Follow [Environment Management](./environment-management.md). In summary:

- Initialize at the earliest appropriate native boundary, before anything depends on it.
- Preserve values and `PATH` entries, avoid duplicates, and never silently remove user entries.
- Use native representations, and avoid hardcoded user directories.
- Keep changes to the current process and its children.
- Never require interactive files for values that scripts need.

## 11. Interactive Initialization

- **Prompt:** detect the provider, keep user preferences, assume no terminal emulator, and fall back to a native prompt.
- **Completion:** use the native system. Enhancements must not break it.
- **Bindings:** minimize conflicts.
- **Integrations and plugins:** fuzzy finding, navigation, history, and search load only after prerequisite checks.

Document and test any required order. One failure MUST NOT block other features, and unsupported terminal features degrade gracefully.

## 12. Optional Integration Initialization

Tools are optional, and Shell Config does not install, update, or natively configure them.

Each integration MUST define its executable, shells, platforms, version or capability, initialization mechanism, context, ownership, disable and override controls, failure behavior, and tests.

Use native discovery, without hardcoded paths or repeated expensive lookups. Skip missing tools quietly. Record success only after setup actually succeeds.

## 13. Startup Safety

Startup MUST NOT:

- Install or update software.
- Download dependencies, clone repositories, or run untrusted remote scripts.
- Deploy configuration or modify unrelated files.
- Perform destructive or provisioning filesystem operations. Shell-managed history and caches are allowed.
- Require privileges or network access.
- Change persistent system settings.

It MUST NOT unexpectedly change existing variables, native behavior, search paths, application settings, user definitions, or user files.

Non-interactive startup writes no messages or control sequences to standard output. Diagnostics go to an appropriate channel without secrets.

## 14. Startup Performance

Minimize external processes, discovery, scans, command substitutions, and module loading. Prefer native autoloading or deferred loading where command behavior stays predictable.

Measure clean, interactive, login, and non-interactive startup, first and repeated runs, with and without integrations. Set numerical targets only after baselines exist.

## 15. Error Handling and Diagnostics

Classify errors as required failures, missing prerequisites, unsupported capabilities, invalid configuration, integration, platform, permission, or context failures.

Diagnostics SHOULD name the component, explain the cause and next step, and expose no secrets. Required failures are never suppressed. Report optional failures when useful or in diagnostic mode.

Configuration MUST preserve meaningful exit statuses and MUST NOT change the status of unrelated operations.

## 16. Validation Requirements

### 16.1 Contexts

Cover the applicable combinations of login and interactive modes, local and remote sessions, operating systems, shell versions, configuration enabled and disabled, and integrations present and absent.

### 16.2 Checks

| Area | Verify |
|---|---|
| Initialization | File processing, order, environment, `PATH`, isolation, detection, ownership, exit status |
| Non-interactive | No output, prompt, bindings, terminal commands, network access, or file changes |
| Performance | No added processes, repeated discovery, or unnecessary loading |
| Regressions | Native behavior, user configuration, scripts, and optional status of integrations are intact |

### 16.3 Platforms and evidence

Native Windows, WSL, MSYS2, and Git Bash are distinct. One system's results do not cover another.

Record shell and system versions, environment, architecture where relevant, context, command, outcome, exit status, skips, limitations, and date. A test passes only if it ran.

## 17. Architectural Constraints

1. Each shell uses native startup mechanisms, isolated from the others.
2. Login and interactive are separate properties.
3. Non-interactive runs load no interactive features and print nothing unexpected.
4. User values and `PATH` entries are preserved.
5. Optional integrations check prerequisites and fail independently.
6. Startup never installs, downloads, deploys, or destroys.
7. Exit statuses are preserved.
8. System, vendor, PowerShell profile, and tool configuration stay outside ownership.
9. No cross-shell runtime dependencies or shared alias registry.
10. Initialization state reflects success, not attempts.
11. Startup behavior is tested.

## 18. Outstanding Decisions

- Entry-point integration and module loading for each shell.
- Deployment contract.
- Environment boundaries and integration loading strategy.
- Diagnostic conventions.
- Performance baselines and targets.
- Minimum versions for Zsh, Fish, and Nushell.
- Platform requirements and automated test coverage.

Record each decision before implementation depends on it. Directory layout is governed by [Repository Boundaries](./repository-boundaries.md).

## 19. Acceptance Criteria

- [ ] Startup files, order, and responsibilities are documented for all five shells.
- [ ] Execution contexts and interactive boundaries are explicit.
- [ ] Environment, `PATH`, and integration requirements are defined.
- [ ] PowerShell profile ownership is assigned to pwsh-config.
- [ ] Safety, deployment separation, performance, errors, and exit status are covered.
- [ ] Validation covers contexts and platforms.
- [ ] Ownership boundaries are respected.
- [ ] Open decisions are tracked.

## 20. References

- [Bash Startup Files](https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html)
- [Zsh Startup Files](https://zsh.sourceforge.io/Doc/Release/Files.html)
- [Fish Configuration Files](https://fishshell.com/docs/current/language.html#configuration)
- [PowerShell about_Profiles](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)
- [Nushell Book](https://www.nushell.sh/book/)
- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [Shell and Platform Support](./shell-support.md)
- [Repository Boundaries](./repository-boundaries.md)
- [HETFS pwsh-config](https://github.com/hetfs/pwsh-config)

---

**HETFS LTD.** Code for a Brighter Future.
