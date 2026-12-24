# HETFS Shell Config Architecture Overview

Native implementations. Explicit ownership. Predictable configuration.

| Field | Value |
| --- | --- |
| Project | HETFS Shell Config |
| Document | Architecture Overview |
| Status | Proposed |
| Version | 1.1 |
| Last updated | 2026-12-24 |

> **Document position.** This overview summarizes architectural direction,
> scope, and responsibilities. Detailed requirements live in
> **System Architecture** and the other architecture documents listed in
> §15. Where this overview and System Architecture differ, System
> Architecture governs. Neither document establishes that a proposed
> feature, platform combination, or deployment mechanism has been
> implemented or validated.

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Architectural Objectives](#2-architectural-objectives)
3. [System Scope](#3-system-scope)
4. [Supported Shells and Platforms](#4-supported-shells-and-platforms)
5. [Architectural Principles](#5-architectural-principles)
6. [Logical Architecture](#6-logical-architecture)
7. [Repository Organization](#7-repository-organization)
8. [Configuration Ownership and Precedence](#8-configuration-ownership-and-precedence)
9. [Environment and Platform Management](#9-environment-and-platform-management)
10. [External Tool Integration](#10-external-tool-integration)
11. [Startup and Deployment Boundaries](#11-startup-and-deployment-boundaries)
12. [Reliability, Security, and Performance](#12-reliability-security-and-performance)
13. [Testing and Compatibility](#13-testing-and-compatibility)
14. [Related Projects](#14-related-projects)
15. [Architecture Documentation](#15-architecture-documentation)
16. [Acceptance Criteria](#16-acceptance-criteria)

---

## 1. Purpose

HETFS Shell Config provides native, modular, and maintainable configuration for command-line shells across supported operating systems and development environments.

The project supports five shells:

- Bash
- Zsh
- Fish
- PowerShell 7+
- Nushell

Each shell is an independent configuration target. Its implementation uses native syntax, startup conventions, environment handling, and runtime capabilities.

This overview establishes the project's architectural direction, scope, and primary responsibilities. Detailed implementation requirements are defined in the architecture documents referenced in §15.

Architectural requirements do not establish that a feature, platform combination, or deployment mechanism has been implemented or validated.

---

## 2. Architectural Objectives

### 2.1 Cross-platform compatibility

Support Linux, macOS, and Windows where the selected shell and its required capabilities are available.

Platform-specific behavior must be explicitly detected and validated.

The architecture must not assume that:

- Every shell is available on every operating system.
- Executables share identical names or locations.
- Filesystem paths follow identical conventions.
- Environment variables behave identically across shells.
- A feature available on one platform is available on another.
- An operating system declaration proves shell compatibility.

### 2.2 Shell-native implementation

Each shell retains its native configuration language, startup conventions, and execution model.

Shared architectural requirements must not become an abstraction that hides important differences between shells.

### 2.3 Modularity

Configuration responsibilities are separated into focused components.

Each module should have:

- One clearly defined responsibility.
- Explicit prerequisites.
- Predictable loading behavior.
- Documented platform and shell compatibility.
- A defined failure strategy.
- Appropriate validation coverage.

Module discovery, ordering, filtering, and disable contracts are defined in **System Architecture §9.5**.

### 2.4 Safe execution

Configuration loading must be predictable and non-destructive.

Normal shell startup must not:

- Install or update software.
- Download remote dependencies.
- Clone repositories.
- Modify unrelated application configuration.
- Perform destructive filesystem operations.
- Create configuration directories.
- Require network connectivity or administrative privileges.

Installation, provisioning, and deployment remain separate workflows.

### 2.5 Explicit ownership

Every configuration asset and command definition has an identifiable owner.

User-owned definitions are preserved by default. HETFS definitions take precedence only when the user explicitly selects that policy.

### 2.6 Maintainability

The project favors understandable native configuration, explicit component responsibilities, minimal dependencies, and automated validation.

Complexity should be introduced only when it solves a documented architectural problem.

---

## 3. System Scope

### 3.1 In scope

HETFS Shell Config owns native shell-side configuration and functionality assigned to this repository, including:

- Shell-specific initialization.
- Environment and session-level PATH management.
- Shell functions and aliases.
- Shell-specific completion.
- Prompt initialization where owned by this project.
- Interactive behavior and key bindings.
- Optional external-tool initialization.
- Runtime, platform, and capability detection.
- Shell-specific diagnostics.
- Configuration tests and documentation.

Each capability must be implemented only where the target shell supports it.

PowerShell profile lifecycle and profile management are owned by the separate HETFS PowerShell Profile project. This repository may provide only explicitly assigned PowerShell-side integration.

### 3.2 Out of scope

The following responsibilities do not belong to this repository:

- Operating system installation and provisioning.
- System package management.
- Installing, updating, or removing external applications.
- Managing editor configuration.
- Managing terminal emulator configuration.
- Managing external application themes, plugins, and native settings.
- General-purpose dotfile synchronization.
- Replacing the native configuration model of supported shells.
- Duplicating PowerShell profile lifecycle management.

External tools may be detected and integrated when available. Their installation, updates, and native configuration remain outside this project's scope.

---

## 4. Supported Shells and Platforms

### 4.1 Official shell scope

| Shell | Minimum version | Development status |
| --- | --- | --- |
| Bash | 4.4+ | In progress |
| Zsh | To be established | In progress |
| Fish | To be established | Planned |
| PowerShell | 7.0+ | Planned |
| Nushell | To be established | Planned |

Minimum versions must be explicitly documented before compatibility is considered stable.

Windows PowerShell 5.1 is outside the supported scope.

### 4.2 Development sequence

Implementation follows the approved sequence:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

Bash and Zsh must reach their agreed implementation and validation milestones before development proceeds to Fish, PowerShell 7+, and Nushell.

### 4.3 Platform scope

The project targets:

- Linux.
- macOS.
- Native Windows.
- Windows Subsystem for Linux (WSL).
- MSYS2.
- Git Bash.

These are distinct environments where shell behavior, executable discovery, filesystem paths, and environment handling may differ.

Support must be classified and validated for each relevant shell and platform combination.

> **macOS Bash 3.2 note.** macOS ships `/bin/bash` 3.2 as the system default.
> That version does not satisfy the Bash 4.4+ minimum. Users on macOS must
> install a supported Bash (for example, via Homebrew) before claiming Bash
> support, or avoid using the system shell. The project does not lower the
> Bash minimum to accommodate macOS system Bash. See **System Architecture §3.1**.

### 4.4 Compatibility policy

The project must distinguish between:

| Classification | Meaning |
| --- | --- |
| Supported | Implemented and validated for the declared environment. |
| Partially supported | Some features or environments remain incomplete. |
| Unsupported | Unavailable or outside the project's scope. |

Pending validation is a tracking status, not a compatibility classification.

The project must not claim support solely because configuration passes a syntax check.

---

## 5. Architectural Principles

### 5.1 Native implementations

Each shell uses its own syntax, runtime mechanisms, and configuration conventions.

Equivalent functionality may have different implementations where shell capabilities differ.

### 5.2 Shell isolation

A shell implementation must not depend on another shell's source files, runtime, functions, variables, or initialization sequence.

### 5.3 No shared runtime

Shared documentation, conventions, and validation standards are permitted.

A cross-shell runtime, configuration generator, alias registry, function registry, or synchronization layer is not part of the architecture.

### 5.4 Optional dependencies

External command-line applications remain optional unless an explicit architecture decision establishes otherwise.

Missing optional applications must not prevent core configuration from loading.

### 5.5 Predictable initialization

Each implementation respects its shell's native startup behavior and execution context.

The project does not impose one universal loading sequence across all shells.

### 5.6 Safe configuration

Normal startup performs no installation, provisioning, network access, or unrelated persistent configuration changes.

### 5.7 Independent validation

Components should be independently understandable and testable. Validation of one shell must not require loading another shell's implementation.

---

## 6. Logical Architecture

The system is organized around distinct responsibilities.

### 6.1 Logical components

| Component | Responsibility |
| --- | --- |
| Native shell entry points | Load applicable configuration using native startup mechanisms. |
| Runtime and platform detection | Identify the shell, version, operating system, environment, and relevant capabilities. |
| Environment management | Configure approved session environment values and PATH entries. |
| Core shell configuration | Provide essential shell behavior, functions, aliases, and native features. |
| Optional integrations | Initialize external applications when prerequisites and context permit. |
| Deployment | Apply declared Shell Config-owned configuration assets through a separate workflow. |
| Testing and validation | Verify syntax, behavior, compatibility, and architectural contracts. |

These components describe logical responsibilities. They do not require identical files, modules, or loading order across shells.

### 6.2 Component relationships

```mermaid
flowchart TD
    A["Native shell startup"] --> B["Shell-specific entry point"]
    B --> C["Runtime and platform detection"]
    B --> D["Environment management"]
    B --> E["Core shell configuration"]
    B --> F["Optional integrations"]
    C --> D
    D --> E
    E --> G["Configured shell session"]
    F --> G
    H["Deployment tooling"] -. "Manages declared assets" .-> B
    I["Tests and validation"] -. "Validates components" .-> B
    I -. "Validates components" .-> C
    I -. "Validates components" .-> D
    I -. "Validates components" .-> E
    I -. "Validates components" .-> F
