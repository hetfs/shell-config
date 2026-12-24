# HETFS Shell Config — System Architecture

Native implementations. Explicit ownership. Independent components.

| Field | Value |
| --- | --- |
| Project | HETFS Shell Config |
| Document | System Architecture |
| Status | Proposed |
| Version | 1.3 |
| Last updated | 2026-12-24 |

> **Scope of this document.** This document defines architectural requirements.
> It does not establish that a proposed component, feature, platform
> combination, or deployment mechanism has been implemented or validated.
> Proposed behavior is not evidence of implemented behavior.

---

## Table of Contents

1. [Purpose](#1-purpose)
2. [Architectural Principles](#2-architectural-principles)
3. [System Scope](#3-system-scope)
4. [Logical Architecture](#4-logical-architecture)
5. [Repository Organization](#5-repository-organization)
6. [Component Responsibilities](#6-component-responsibilities)
7. [Component Dependencies](#7-component-dependencies)
8. [Shell-Specific Architecture](#8-shell-specific-architecture)
9. [Module Architecture](#9-module-architecture)
10. [External Tool Integration](#10-external-tool-integration)
11. [Configuration Ownership and Precedence](#11-configuration-ownership-and-precedence)
12. [Environment and Platform Management](#12-environment-and-platform-management)
13. [Startup and Execution Context](#13-startup-and-execution-context)
14. [Deployment Boundary](#14-deployment-boundary)
15. [Failure Handling and Reliability](#15-failure-handling-and-reliability)
16. [Performance Architecture](#16-performance-architecture)
17. [Security Architecture](#17-security-architecture)
18. [Testing and Validation Architecture](#18-testing-and-validation-architecture)
19. [Architectural Constraints](#19-architectural-constraints)
20. [Decisions and Open Items](#20-decisions-and-open-items)
21. [Acceptance Criteria](#21-acceptance-criteria)
22. [Related Documents](#22-related-documents)

---

## 1. Purpose

This document defines the system architecture of HETFS Shell Config.

It establishes the logical components, ownership boundaries, dependency rules, and validation responsibilities that guide implementation across the project's five officially supported shells:

- Bash
- Zsh
- Fish
- PowerShell 7+
- Nushell

Each shell is an independent configuration target. Implementations use native syntax, startup mechanisms, environment models, and runtime capabilities.

This document defines architectural requirements. It does not establish that a proposed component, feature, platform combination, or deployment mechanism has been implemented or validated.

---

## 2. Architectural Principles

### 2.1 Native implementation

Each shell uses its own native configuration language and runtime mechanisms.

Shared architectural requirements do not justify a shared cross-shell runtime, configuration generator, alias registry, or synchronization layer.

### 2.2 Shell isolation

A shell implementation must not depend on another shell's source files, runtime, functions, variables, or initialization sequence.

Equivalent functionality may have different implementations where the shells have different capabilities.

### 2.3 Explicit ownership

Every configuration asset and command definition has an identifiable owner.

User-owned definitions are preserved by default. HETFS definitions take precedence only when the user explicitly selects that policy.

### 2.4 Separation of concerns

Environment management, core shell behavior, optional integrations, deployment, and validation have distinct responsibilities.

A component must not acquire unrelated responsibilities merely because it is convenient to initialize them together.

### 2.5 Optional dependencies

External command-line applications remain optional unless an explicit architecture decision establishes otherwise.

Missing optional applications must not prevent core configuration from loading.

### 2.6 Predictable initialization

Initialization must respect the target shell's native startup behavior and execution context.

The architecture does not impose an identical loading sequence on every shell.

### 2.7 Safe startup

Normal shell startup must not install, update, download, clone, provision, or modify unrelated application configuration.

### 2.8 Independent validation

Components must be testable independently where practical. Validation of one shell must not require loading another shell's implementation.

---

## 3. System Scope

### 3.1 Official shell scope

| Shell | Minimum version | Development status |
| --- | --- | --- |
| Bash | 4.4+ | In progress |
| Zsh | To be defined | In progress |
| Fish | To be defined | Planned |
| PowerShell | 7.0+ | Planned |
| Nushell | To be defined | Planned |

Minimum versions must be established and validated before compatibility is declared stable.

Windows PowerShell 5.1 is outside the supported scope.

**macOS Bash 3.2 note.** macOS ships `/bin/bash` 3.2 as the system default. This version does not satisfy the Bash minimum. Users on macOS must install a supported Bash (for example, via Homebrew) or avoid claiming Bash support on the system shell. The architecture does not permit lowering the Bash minimum to accommodate system Bash 3.2.

### 3.2 Platform scope

The project targets Linux, macOS, and Windows environments where the selected shell is available.

Platform compatibility must be evaluated independently for relevant environments:

- Native Linux
- Native macOS
- Native Windows
- Windows Subsystem for Linux (WSL)
- MSYS2
- Git Bash

An operating system declaration does not establish support for every shell or execution environment on that operating system.

### 3.3 Development sequence

Implementation follows the approved development order:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

Bash and Zsh must reach the agreed implementation and validation milestones before development moves to Fish, PowerShell 7+, and Nushell.

### 3.4 Responsibilities in scope

The project owns the shell-side behavior assigned to this repository, including:

- Native shell initialization.
- Shell-specific environment configuration.
- Session-level PATH management.
- Functions and aliases.
- Interactive behavior.
- History and completion configuration.
- Key bindings.
- Prompt initialization where assigned to this project.
- Optional external-tool initialization.
- Shell-specific diagnostics.
- Configuration tests and documentation.

Each responsibility must respect the target shell's native behavior and the ownership boundaries of related projects.

### 3.5 Responsibilities outside scope

The following are not general responsibilities of Shell Config:

- Operating system installation and provisioning.
- Package manager lifecycle management.
- Installing, updating, or removing external applications.
- Managing editor configuration.
- Managing terminal emulator configuration.
- Owning external applications' native configuration files.
- Replacing the native configuration models of supported shells.
- General-purpose dotfile synchronization.

PowerShell profile lifecycle and profile management belong to the separate HETFS PowerShell Profile project. Shell Config must not duplicate that project's ownership.

---

## 4. Logical Architecture

The architecture defines seven logical responsibilities:

1. Native shell entry points.
2. Runtime and platform detection.
3. Environment management.
4. Core shell configuration.
5. Optional external-tool integration.
6. Deployment and configuration management.
7. Testing and validation.

These are conceptual responsibilities, not mandatory runtime layers or a universal initialization pipeline.

A shell may combine responsibilities in a native file, split them across multiple files, or use its own loading mechanism. The implementation must remain understandable and preserve native startup semantics.

### 4.1 Logical component model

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
    I["Tests and validation"] -. "Validates" .-> B
    I -. "Validates" .-> C
    I -. "Validates" .-> D
    I -. "Validates" .-> E
    I -. "Validates" .-> F
