# Module Design

**Project:** HETFS Shell Config
**Document:** Module Design
**Status:** Proposed
**Version:** 1.0
**Last Updated:** 2026-12-21

---

## 1. Purpose

This document defines the module architecture and design rules for HETFS Shell Config.

It establishes how shell-specific functionality is organized, loaded, validated, and maintained across the five officially supported shells:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

The objective is to provide a modular, maintainable, and predictable configuration system without forcing different shells into an artificial shared implementation.

Each shell MUST use its native configuration language and loading mechanisms. Shared architectural principles should provide consistency without requiring identical internal structures.

## 2. Design Principles

All modules MUST follow these principles.

### 2.1 Shell-native implementation

Each shell MUST use its native syntax, runtime behavior, and configuration conventions.

The project MUST NOT introduce a generic abstraction that makes native shell configuration harder to understand or maintain.

### 2.2 Single responsibility

Each module MUST have one clearly defined responsibility.

Modules SHOULD be small enough to understand, test, and maintain independently.

### 2.3 Explicit dependencies

A module MUST declare or document its dependencies.

Modules MUST NOT rely on undocumented loading order, implicit global state, or unrelated configuration side effects.

### 2.4 Optional by default

Integrations with external tools MUST be optional unless a documented architectural decision identifies a dependency as mandatory.

A missing optional executable MUST NOT prevent unrelated shell configuration from loading.

### 2.5 Safe initialization

Module loading MUST NOT install software, download files, update packages, or perform destructive operations.

Initialization SHOULD configure the current shell session without unexpectedly modifying persistent system state.

### 2.6 Predictable behavior

A module MUST behave consistently across repeated initialization attempts within the limits of the target shell's runtime.

It MUST avoid duplicate environment entries, repeated event registration, conflicting aliases, and unnecessary filesystem operations.

### 2.7 Independent validation

Modules SHOULD be testable independently where practical.

A module MUST NOT require the entire configuration system to be loaded merely to validate its syntax or basic behavior.

## 3. Module Architecture

The architecture separates shell configuration into logical responsibilities.

### 3.1 Core modules

Core modules provide the essential shell configuration required by the project.

Examples include:

- Environment initialization.
- Path management.
- Shell capability detection.
- Core interactive settings.
- Shared shell-level utilities.

Core modules MUST NOT depend on optional external applications.

### 3.2 Feature modules

Feature modules provide optional shell functionality.

Examples include:

- Navigation helpers.
- Search and filtering helpers.
- Git-related shell functions.
- Interactive command enhancements.
- Development workflow helpers.

A feature module MUST NOT be loaded when its required shell capabilities are unavailable.

### 3.3 Integration modules

Integration modules connect shell functionality with external applications.

Examples include:

- `fzf`
- `starship`
- `zoxide`
- `direnv`
- `yazi`

An integration module MUST:

- Detect whether the executable is available.
- Verify that the current shell supports the required integration.
- Use the application's supported initialization mechanism.
- Avoid installing or updating the application.
- Handle unavailable or failed integrations safely.
- Avoid changing unrelated shell behavior.

The examples above are illustrative. They do not establish a mandatory dependency list.

### 3.4 Platform modules

Platform-specific modules provide behavior that depends on the operating system or execution environment.

Examples include:

- Windows-specific behavior.
- Linux-specific behavior.
- macOS-specific behavior.
- WSL-specific compatibility.
- Environment-specific path handling.

Platform-specific behavior SHOULD remain isolated from portable shell functionality.

### 3.5 Diagnostic and validation modules

Diagnostic functionality provides visibility into configuration state.

Examples include:

- Configuration status.
- Runtime capability checks.
- Module availability.
- Integration diagnostics.
- Startup troubleshooting.

Diagnostics MUST NOT silently modify the user's environment.

## 4. Module Organization

The repository MUST maintain a clear separation between shell-specific implementations and shared documentation or validation resources.

The proposed logical structure is:

```text
shell-config/
├── shells/
│   ├── bash/
│   ├── zsh/
│   ├── fish/
│   ├── powershell/
│   └── nushell/
├── shared/
│   ├── documentation/
│   └── metadata/
├── tests/
│   ├── bash/
│   ├── zsh/
│   ├── fish/
│   ├── powershell/
│   └── nushell/
└── docs/
    └── architecture/
```

This is a proposed logical layout, not an assertion about existing repository files.

The final directory structure MUST be documented before implementation.

### 4.1 Shell-specific directories

Each shell directory MUST contain only files relevant to that shell's implementation.

For example:

- Bash configuration MUST use Bash-compatible syntax.
- Zsh configuration MUST use Zsh-compatible syntax.
- Fish configuration MUST use Fish syntax.
- PowerShell configuration MUST use PowerShell 7+ syntax.
- Nushell configuration MUST use Nushell syntax.

A module MUST NOT be placed in a shell directory if it cannot execute in that shell.

### 4.2 Shared resources

The shared directory is reserved for resources that genuinely apply across multiple shells.

Examples include:

- Architecture documentation.
- Module design specifications.
- Validation metadata.
- Cross-shell compatibility information.

Shared resources MUST NOT become a location for shell-specific executable code written in a generic or ambiguous format.

### 4.3 Tests

Tests SHOULD follow the organization of the implementation.

Each shell MUST have a clearly identifiable validation area.

Cross-shell tests SHOULD verify shared architectural requirements without assuming that all shells implement identical behavior.

## 5. Module Naming

Module names MUST be descriptive, consistent, and easy to identify.

Use lowercase names with hyphens for logical module names where the shell's naming conventions allow them.

Examples:

- `environment`
- `path`
- `navigation`
- `git`
- `completion`
- `prompt`
- `fzf`
- `zoxide`
- `diagnostics`

Shell-native file extensions and naming conventions MUST be preserved.

| Shell | Typical file extension | Implementation convention |
| --- | --- | --- |
| Bash | `.bash` or `.sh` | Bash-compatible scripts |
| Zsh | `.zsh` | Zsh-native scripts |
| Fish | `.fish` | Fish functions and configuration |
| PowerShell | `.ps1` | PowerShell scripts and modules |
| Nushell | `.nu` | Nushell scripts and modules |

A shared logical module name does not imply that implementations must have identical APIs or internal structures.

## 6. Module Contract

Every module MUST have a clearly documented responsibility and expected behavior.

At minimum, its documentation SHOULD identify:

| Attribute | Description |
| --- | --- |
| Name | Logical module name |
| Shell | Target shell |
| Purpose | Responsibility of the module |
| Dependencies | Required shell capabilities or external tools |
| Loading condition | When the module should be initialized |
| Side effects | Environment or session changes |
| Failure behavior | Expected behavior when initialization fails |
| Validation | Syntax and behavior checks |

The contract is conceptual. It does not require every shell to implement an identical metadata format.

### 6.1 Responsibility

A module MUST have one primary responsibility.

A module that manages environment variables SHOULD NOT also install applications or modify unrelated application configuration.

### 6.2 Dependencies

Dependencies MUST be explicit.

A module SHOULD distinguish between:

- Required shell capabilities.
- Optional shell capabilities.
- Required external executables.
- Optional external executables.
- Platform-specific requirements.

A missing optional dependency MUST NOT cause unrelated modules to fail.

### 6.3 Side effects

Modules MUST document meaningful side effects.

Examples include:

- Adding an executable directory to `PATH`.
- Defining shell functions.
- Registering completion handlers.
- Configuring interactive prompt behavior.
- Setting session environment variables.

Modules MUST avoid unexpected persistent changes.

## 7. Module Loading

Module loading MUST be predictable and shell-native.

### 7.1 Loading sequence

The logical initialization sequence SHOULD follow this order:

1. Determine the current shell and execution context.
2. Detect operating system and platform capabilities.
3. Initialize essential environment settings.
4. Configure executable search paths.
5. Load core shell behavior.
6. Load optional feature modules.
7. Initialize available external tool integrations.
8. Configure interactive behavior.
9. Expose diagnostic functionality.

This is a logical sequence, not a requirement to create a single shared loader implementation.

Each shell MUST use its native entry points and initialization mechanisms.

### 7.2 Dependency ordering

A module MUST NOT load before its required dependencies are available.

For example, an integration module that requires an executable directory in `PATH` MUST be initialized after the relevant path configuration.

Dependency ordering MUST be explicit rather than accidental.

### 7.3 Conditional loading

Modules MUST check their prerequisites before initialization.

Conditional loading SHOULD account for:

- Current shell.
- Operating system.
- Interactive or non-interactive execution.
- Login or non-login execution where relevant.
- Required executable availability.
- Required shell capabilities.

### 7.4 Failure isolation

An optional module failure MUST NOT prevent unrelated modules from loading.

Failures MUST be handled in a way that preserves useful diagnostics without hiding important errors.

Core configuration failures SHOULD be distinguishable from optional integration failures.

## 8. Shell Execution Context

Shell configuration must distinguish between interactive and non-interactive execution.

### 8.1 Interactive shells

Interactive configuration MAY include:

- Prompt initialization.
- Command-line completion.
- Interactive key bindings.
- Navigation helpers.
- Interactive search tools.
- User-facing aliases.

These features MUST NOT be initialized unnecessarily in non-interactive sessions.

### 8.2 Non-interactive shells

Non-interactive shells SHOULD receive only the environment and functionality required by their execution context.

They MUST NOT automatically initialize expensive interactive integrations.

The configuration MUST avoid unexpected output that can interfere with:

- Shell scripts.
- Command substitution.
- Automation.
- Remote command execution.
- Build and deployment processes.

### 8.3 Login and non-login shells

Login and non-login shell behavior MUST be documented for each supported shell.

Environment initialization MUST avoid duplicate execution when shell startup files are chained or sourced more than once.

The implementation MUST respect each shell's native startup behavior.

## 9. Environment and PATH Modules

Environment configuration SHOULD be separated from unrelated interactive functionality.

### 9.1 Environment variables

Environment modules MAY define shell session variables required by the user's environment.

They MUST:

- Avoid overwriting user-defined values without an explicit policy.
- Use platform-appropriate values.
- Avoid exposing secrets.
- Avoid persistent system modifications.
- Document non-obvious variables.

### 9.2 PATH management

`PATH` configuration MUST be safe and predictable.

The implementation SHOULD:

- Check whether a directory exists when appropriate.
- Avoid adding the same directory repeatedly.
- Preserve existing entries.
- Respect platform-specific path conventions.
- Avoid assuming that a particular package manager owns executable locations.

`PATH` changes MUST NOT depend on a hardcoded machine-specific path.

### 9.3 Environment ownership

Shell Config may configure session-level environment variables.

It MUST NOT become the authoritative manager for application-specific environment configuration owned by another repository or application.

## 10. External Tool Integrations

External tools MUST be integrated through optional, isolated modules.

### 10.1 Executable detection

Before invoking an external tool, the integration MUST determine whether the executable is available.

The implementation MUST use the target shell's native executable-discovery mechanism.

It MUST NOT assume that a tool is installed merely because another HETFS repository supports it.

### 10.2 Initialization

When an application provides an official shell initialization command, the integration SHOULD use that supported mechanism.

The integration MUST NOT reproduce the application's internal initialization logic unless there is a documented technical reason.

### 10.3 Configuration ownership

Shell Config owns the shell-side integration only.

For example:

- Shell Config may initialize `zoxide` for a supported shell.
- Shell Config may configure `fzf` shell key bindings when supported.
- Shell Config may initialize `starship` for interactive prompts.

This does not make Shell Config responsible for installing these applications or owning their native configuration files.

### 10.4 Missing dependencies

If an optional executable is unavailable:

- The integration MUST be skipped safely.
- The rest of shell initialization MUST continue.
- Diagnostics SHOULD explain that the integration is unavailable.
- The configuration MUST NOT attempt an automatic installation.

### 10.5 Integration failure

If initialization fails, the module SHOULD report a useful diagnostic when appropriate.

Failure handling MUST avoid breaking the entire interactive shell unless the failed capability is explicitly required.

## 11. Functions, Aliases, and Completions

### 11.1 Functions

Functions MUST have clear names and responsibilities.

They SHOULD:

- Use shell-native argument handling.
- Preserve meaningful exit codes.
- Avoid unexpected global state changes.
- Handle missing dependencies.
- Provide useful error messages.
- Avoid shadowing important native commands without explicit justification.

### 11.2 Aliases

Aliases SHOULD be used for simple command substitutions.

Complex behavior SHOULD be implemented through functions or shell-native commands rather than long or fragile aliases.

The project MUST avoid unnecessary overrides of common native commands.

### 11.3 Completions

Completion configuration MUST use the target shell's supported completion mechanisms.

Completion initialization SHOULD be conditional on the required application and shell capabilities.

A missing optional completion provider MUST NOT break shell startup.

## 12. Prompt and Interactive Modules

Prompt configuration MUST remain separate from core environment initialization.

Prompt integrations SHOULD:

- Initialize only in interactive sessions.
- Detect the selected prompt provider.
- Avoid conflicting prompt implementations.
- Preserve a usable fallback when an optional prompt tool is unavailable.
- Avoid unnecessary startup work.

The project MUST NOT initialize multiple competing prompt providers without an explicit configuration policy.

Interactive enhancements such as key bindings and command-line widgets MUST be isolated from non-interactive configuration.

## 13. Idempotency and State Management

Module initialization SHOULD be idempotent.

Repeated initialization MUST NOT unnecessarily:

- Duplicate `PATH` entries.
- Redefine conflicting functions.
- Register duplicate event handlers.
- Reinitialize expensive integrations.
- Create persistent files.
- Modify unrelated application settings.

Where a shell does not provide a native idempotency mechanism, the implementation SHOULD use a simple and documented approach appropriate to that shell.

Modules MUST NOT introduce a shared state mechanism solely to force identical behavior across different shells.

## 14. Performance Requirements

Shell startup performance is a design requirement.

Modules MUST avoid unnecessary work during startup.

Implementations SHOULD:

- Avoid network operations.
- Avoid package-manager queries.
- Avoid expensive filesystem scans.
- Avoid unnecessary subprocess creation.
- Load optional integrations conditionally.
- Defer nonessential operations where the shell supports it.
- Keep non-interactive initialization minimal.

Startup performance MUST be measured and evaluated using the native shell runtime.

The project SHOULD establish measurable startup targets after baseline measurements are available.

No unverified startup-time target is established by this document.

## 15. Security Requirements

Modules MUST follow secure shell scripting practices.

They MUST:

- Avoid evaluating untrusted input as executable code.
- Avoid downloading or executing remote scripts during startup.
- Avoid exposing credentials and tokens.
- Avoid unnecessary privilege escalation.
- Avoid destructive filesystem operations.
- Validate external inputs where applicable.
- Avoid insecure temporary-file handling.
- Preserve user-owned configuration.

Shell-specific security behavior MUST be validated using the appropriate native tools.

## 16. Testing Requirements

Every implemented module MUST have appropriate validation.

### 16.1 Static validation

At minimum, CI SHOULD validate shell syntax using native tools:

| Shell | Validation |
| --- | --- |
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell | PowerShell parser validation |
| Nushell | Native parser validation |

The exact commands and supported runtime versions MUST be documented in the testing architecture.

### 16.2 Module tests

Tests SHOULD verify:

- Expected module behavior.
- Dependency detection.
- Missing executable handling.
- Conditional loading.
- Error isolation.
- Idempotency.
- Platform-specific behavior.
- Non-interactive safety.

### 16.3 Integration tests

Integration tests SHOULD verify that modules work correctly with their intended shell entry points and supported external tools.

Tests MUST NOT require every optional application to be installed on every CI runner.

Where practical, missing-dependency scenarios SHOULD be tested explicitly.

### 16.4 Regression tests

Fixes for module loading, startup behavior, environment handling, and integration failures SHOULD include regression tests.

A previously fixed failure MUST NOT be reintroduced through an unrelated module change.

## 17. Documentation Requirements

Every significant module SHOULD have documentation describing:

- Its purpose.
- Supported shells.
- Dependencies.
- Initialization conditions.
- Configuration behavior.
- Side effects.
- Failure behavior.
- Validation requirements.

Architecture documentation MUST remain consistent with the implemented module structure.

Documentation MUST NOT describe proposed functionality as implemented functionality.

## 18. Architectural Constraints

The following constraints are mandatory:

1. The five official shells remain the project's supported scope.
2. Shell implementations remain native to their respective runtimes.
3. Optional integrations remain isolated from core configuration.
4. Shell startup MUST NOT install, update, or download software.
5. Non-interactive shells MUST NOT load unnecessary interactive features.
6. External tool configuration ownership MUST remain e
