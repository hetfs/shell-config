# Startup Lifecycle

**Predictable initialization. Native startup behavior. Safe execution.**

| Field | Value |
|---|---|
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.3 |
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

The goal is predictable startup that respects native behavior, automation, and user-owned configuration. These requirements do not imply that every implementation or integration is complete.

## 2. Startup Design Principles

| Principle | Requirement |
|---|---|
| Native | Respect each shell's startup files, execution model, environment, and host behavior. |
| Separated | Keep environment setup apart from interactive configuration. |
| User-controlled | Preserve user configuration and require authorization for persistent changes. |
| Lightweight | Minimize processes, scans, repeated discovery, and unnecessary work. |
| Independent | No shell depends on another's runtime, syntax, or configuration. |
| Deployment-free | Startup only loads what is already deployed. |
| Failure-isolated | Optional failures do not block unrelated configuration. |
| Evidence-based | Behavior and compatibility claims require validation. |

Ownership follows the [Configuration Contract](./configuration-contract.md).

## 3. Execution Contexts

| Context | Meaning | Typical work |
|---|---|---|
| Login | Part of a login session, or explicitly started as login | Session environment, login behavior |
| Interactive | Accepts direct user input | Prompt, completion, bindings, aliases, integrations |
| Non-interactive | Scripts, CI, substitution, subprocesses, remote commands | Only what the commands need |

Login and interactive are independent, so all four combinations can occur. Detect each natively and never infer one from the other. Non-interactive startup MUST NOT emit output that breaks scripts, pipelines, or machine-readable data.

### 3.1 Remote execution

SSH commands, PowerShell remoting, and runners may load different files. Do not assume a terminal, loaded interactive or local configuration, available input, or unchanged inherited variables. Never require input or interactive capabilities.

## 4. Logical Startup Lifecycle

```mermaid
flowchart TD
    A["Shell process starts"] --> B["Native startup processing"]
    B --> C["Detect execution context"]
    C --> D["Initialize approved environment"]
    D --> E["Configure approved PATH entries"]
    E --> F["Load required core configuration"]
    F --> G{"Interactive?"}
    G -->|Yes| H["Load interactive configuration"]
    H --> I["Initialize available integrations"]
    G -->|No| J["Skip interactive configuration"]
    I --> K["Shell ready"]
    J --> K
```

This is a dependency model, not a shared loader. Each implementation MUST document its startup files, order, dependencies, and context boundaries. Required failures MUST be reported, optional ones MUST NOT block other configuration, and the shell SHOULD stay usable where safe.

## 5. Bash Startup Lifecycle

Bash 4.4 or newer is required.

### 5.1 Startup files

| File | Read when |
|---|---|
| `/etc/profile` | Login |
| `~/.bash_profile` | Login, if present |
| `~/.bash_login` | Login, if the file above is absent |
| `~/.profile` | Login, if both files above are absent |
| `~/.bashrc` | Interactive non-login |
| File named by `BASH_ENV` | Non-interactive, if set |
| `~/.bash_logout` | Login shell exit |

Some distributions also load a system `bashrc`. A login file may source `~/.bashrc`, but do not assume so.

### 5.2 Special cases

- A non-interactive shell started by a remote daemon may read `~/.bashrc`.
- POSIX mode and invocation as `sh` change startup.
- `--login`, `--noprofile`, and `--norc` alter processing.
- `BASH_ENV` can add initialization to non-interactive processes.

Guard against unintended interactive initialization in all of these.

### 5.3 Responsibilities

| Context | Shell Config |
|---|---|
| Login | Approved login environment |
| Interactive | Modules, aliases, functions, completion, prompt, integrations |
| Non-interactive | Only explicitly required lightweight behavior |
| Logout | Nothing by default |

### 5.4 Configuration precedence

| `HETFS_CONFIG_PRECEDENCE` | Behavior |
|---|---|
| `user` or unset | Preserve existing aliases and functions. |
| `hetfs` | HETFS definitions take precedence. |
| Invalid | Use `user` and issue a diagnostic. |

The optional local configuration loads after HETFS modules, so its definitions can override them. This stays native, with no shared registry or synchronization.

Reference: [Bash Startup Files](https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html).

## 6. Zsh Startup Lifecycle

### 6.1 Order

| Order | Files | Read when | Responsibility |
|---|---|---|---|
| 1 | `/etc/zshenv`, `.zshenv` | Normally always | Minimal environment |
| 2 | `/etc/zprofile`, `.zprofile` | Login | Login environment |
| 3 | `/etc/zshrc`, `.zshrc` | Interactive | Interactive configuration |
| 4 | `/etc/zlogin`, `.zlogin` | Login | Post-interactive behavior |
| Exit | `.zlogout`, `/etc/zlogout` | Login exit | Logout |

User files are found in `ZDOTDIR`, defaulting to home. If `.zshenv` changes it, that first file is still read from the original location. System paths vary.

### 6.2 Environment initialization

`.zshenv` affects scripts, so it stays minimal. It MAY set approved defaults and paths. It MUST NOT load prompts, bindings, widgets, completion enhancements, terminal-dependent or expensive features, create directories, or provision anything.

### 6.3 Interactive initialization

`.zshrc` runs this order:

1. Confirm the shell is interactive.
2. Check `HETFS_ZSH_DISABLE`.
3. Prevent repeat initialization.
4. Load required modules: editor, options, history, completion.
5. Load optional modules: eza, general, Git, Docker, and SSH aliases.
6. Load optional integrations: Starship, zoxide, plugins, fzf.
7. Load the required fallback prompt.
8. Mark initialization successful.

A missing or failing required module stops initialization and reports an error. Missing optional modules are skipped, and their failures are reported without blocking others. The fallback prompt loads last so it can cover a missing or disabled Starship.

### 6.4 Configuration precedence

Zsh follows the values in 5.4, implemented natively. It has no local configuration stage equivalent to Bash's, so do not claim identical override behavior.

### 6.5 Constraints

- `.zshrc` returns immediately in non-interactive shells.
- Required and optional modules stay separate.
- Re-sourcing does not repeat successful initialization.
- Startup never installs, updates, or clones plugins. Updates are explicit user actions.

Reference: [Zsh Startup Files](https://zsh.sourceforge.io/Doc/Release/Files.html).

## 7. Fish Startup Lifecycle

Fish support is planned.

### 7.1 Startup files

Fish reads `conf.d/` snippets, then system configuration, then user configuration. Exact order and locations depend on version and installation. Functions in `functions/` autoload when invoked, which SHOULD be preferred to eager loading.

### 7.2 Context

Configuration runs non-interactively too:

```fish
if status is-interactive
    # Prompt, bindings, completion enhancements, integrations
end

if status is-login
    # Login-specific behavior
end
```

### 7.3 Responsibilities

Use `config.fish` for main integration, `conf.d/` for small deployed snippets, and `functions/` for autoloading. Shell Config claims no system or vendor directories.

Reference: [Fish Configuration Files](https://fishshell.com/docs/current/language.html#configuration).

## 8. PowerShell 7+ Startup Lifecycle

[HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile) owns profile lifecycle, deployment, configuration, and entry points.

### 8.1 Profile order

1. `$PROFILE.AllUsersAllHosts`
2. `$PROFILE.AllUsersCurrentHost`
3. `$PROFILE.CurrentUserAllHosts`
4. `$PROFILE.CurrentUserCurrentHost`

Paths vary by platform, installation, and host.

### 8.2 Ownership

Shell Config MAY provide approved integration under an agreed contract. It MUST NOT replace profiles, create competing entry points, or load them by undocumented means.

### 8.3 Execution context

`-NoProfile` disables profiles. `-NonInteractive` disables prompting but not profile loading. Remoting and automation may use other hosts. Integration code MUST NOT assume a terminal, and MUST use tested checks for host capabilities, redirection, invocation, and remoting.

### 8.4 Execution policy

Policy can stop profiles running on Windows. Startup MUST NOT change or bypass it.

Reference: [about_Profiles](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles).

## 9. Nushell Startup Lifecycle

Nushell support is planned.

### 9.1 Configuration files

| File or location | Responsibility |
|---|---|
| `env.nu` | Variables, search paths, platform settings |
| `config.nu` | Commands, aliases, bindings, completion, prompt, options |
| Autoload directories | Modular configuration |
| `login.nu` | Login behavior where supported |

`env.nu` loads before `config.nu`. Autoload, login, script, and command behavior vary, so verify on the chosen minimum version.

### 9.2 Rules

- Guard interactive behavior with `$nu.is-interactive`, and use `$nu.is-login` for login.
- Preserve environment values unless an override is authorized.
- Assume no POSIX semantics.
- Generate no integration files at startup.
- Design around parse-time resolution of `source` paths.

Reference: [Nushell Configuration](https://www.nushell.sh/book/configuration.html).

## 10. Environment and PATH Initialization

Follow [Environment Management](./environment-management.md):

- Initialize at the earliest appropriate boundary.
- Preserve inherited values and entry order unless an override is documented.
- Add `PATH` entries without duplicates, using native representations.
- Avoid hardcoded user directories and never create missing ones.
- Keep changes to the current process and its children.
- Never require interactive files for values that automation needs.

## 11. Interactive Initialization

Prompts, completion, bindings, widgets, aliases, functions, navigation, search, history, and plugins load here. Each has a documented owner, prerequisites, order, disable control, and failure behavior. Optional failures do not block others, and unsupported terminal features degrade gracefully.

## 12. Optional Integration Initialization

Tools are optional unless a decision says otherwise. Document each integration's:

| Item | Description |
|---|---|
| Executable | Command and discovery |
| Shells and platforms | Where it works and was validated |
| Version | Minimum or capability |
| Initialization and context | Mechanism and required modes |
| Ownership and controls | Owner, disable and override variables |
| Failure and tests | Handling and validation |

Startup never installs or configures applications. Skip missing tools, and record success only after setup succeeds.

## 13. Startup Safety

Startup MUST NOT:

- Install or update software, download, or clone.
- Run untrusted remote scripts.
- Deploy configuration, provision directories, or modify unrelated files.
- Perform destructive operations.
- Require privileges or network access.
- Change persistent system or application settings.
- Silently overwrite user configuration.

Shell-managed history and cache writes are allowed under the ownership and safety policies. Non-interactive startup writes nothing unexpected to standard output, and diagnostics expose no secrets.

## 14. Startup Performance

Minimize processes, repeated discovery and detection, scans, package queries, module loading, and duplicate work. Defer work where command behavior stays predictable.

Measure clean, interactive, login, and non-interactive startup, first and repeated, with integrations on and off. Base targets on recorded baselines.

## 15. Error Handling and Diagnostics

Classify errors as required module, prerequisite, capability, configuration, integration, platform, permission, or context failures. Diagnostics SHOULD name the component, cause, and next step.

Required failures are never suppressed, optional ones stay isolated, and exit statuses are preserved.

## 16. Validation Requirements

### 16.1 Contexts

Cover applicable login and interactive combinations, local and remote sessions, systems, minimum and current versions, configuration on and off, and integrations present and absent.

### 16.2 Checks

| Area | Validate |
|---|---|
| Syntax | Native parser |
| Initialization | Files, order, loading, exit status |
| Context | Login, interactive, non-interactive |
| Environment | Preservation, `PATH`, propagation |
| Ownership | User definitions and boundaries |
| Failures | Required and optional modules |
| Safety | No installation, network, or unintended changes |
| Performance | Overhead and repeated discovery |

### 16.3 Evidence

Treat native Windows, WSL, MSYS2, and Git Bash separately. Record shell and system versions, environment, context, command, exit status, skips, limitations, and date. A test passes only if it ran.

## 17. Architectural Constraints

1. Each shell uses isolated, native startup.
2. Login and interactive are separate properties.
3. Non-interactive runs load no interactive features.
4. User values and `PATH` entries are preserved.
5. Optional integrations fail independently.
6. Startup never installs, downloads, deploys, or destroys.
7. Exit statuses are preserved.
8. System, vendor, PowerShell profile, and application configuration stay outside ownership.
9. No shared cross-shell registry or runtime.
10. Initialization state reflects success.

## 18. Outstanding Decisions

- Entry points and module loading for each shell.
- Deployment and PowerShell integration contracts.
- A local configuration stage for Zsh.
- Diagnostic conventions and performance targets.
- Minimum versions for Zsh, Fish, and Nushell.
- Automated startup coverage.

## 19. Acceptance Criteria

- [ ] Files, order, and contexts are documented for all five shells.
- [ ] Interactive and environment boundaries are explicit.
- [ ] Precedence and integration behavior are documented per shell.
- [ ] PowerShell profile ownership stays with HETFS PowerShell Profile.
- [ ] Safety, failure handling, and exit status are defined.
- [ ] Validation covers contexts and platforms.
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

---

**HETFS LTD.** Code for a Brighter Future.
