Module Design

Project: HETFS Shell Config
Document: Module Design
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

---

1. Purpose

This document defines the module architecture and design requirements for HETFS Shell Config.

It establishes how shell-specific functionality is organized, initialized, validated, and maintained across the five officially supported shells:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

The objective is to provide a modular, maintainable, and predictable configuration system without forcing different shells into an artificial shared implementation.

Each shell MUST use its native configuration language, runtime behavior, and loading mechanisms. Shared architectural principles provide consistency without requiring identical internal structures or APIs.

This document defines the logical module architecture and its design constraints. It does not establish that the proposed implementation structure or functionality already exists.

2. Design Principles

All modules MUST follow the principles in this section.

2.1 Shell-native implementation

Each shell MUST use its native syntax, runtime behavior, and configuration conventions.

The project MUST NOT introduce a generic abstraction that makes native shell configuration harder to understand, maintain, or debug.

Shared design principles MAY guide different implementations, but they MUST NOT require identical implementation details.

2.2 Single responsibility

Each module MUST have one clearly defined primary responsibility.

Modules SHOULD remain small enough to understand, validate, and maintain independently.

A module MUST NOT combine unrelated responsibilities merely to reduce the number of files.

2.3 Explicit dependencies

Module dependencies MUST be documented.

Modules MUST NOT rely on undocumented loading order, implicit global state, or unrelated configuration side effects.

Dependencies SHOULD be limited to the capabilities required by the module.

2.4 Optional integrations

Integrations with external applications MUST remain optional unless an approved architectural decision explicitly establishes a mandatory dependency.

A missing optional executable MUST NOT prevent unrelated shell configuration from loading.

Optional functionality MUST degrade gracefully when its prerequisites are unavailable.

2.5 Safe initialization

Module initialization MUST NOT:

- Install software.
- Download files or execute remote scripts.
- Update packages or applications.
- Perform destructive filesystem operations.
- Modify persistent system configuration unexpectedly.

Initialization SHOULD configure the current shell session and preserve user-controlled state.

2.6 Predictable behavior

Modules MUST behave predictably across repeated initialization attempts within the limits of the target shell.

They SHOULD avoid:

- Duplicate environment entries.
- Repeated event registration.
- Conflicting function or alias definitions.
- Repeated integration initialization.
- Unnecessary filesystem operations.

2.7 Independent validation

Modules SHOULD be independently testable where practical.

A module MUST NOT require the entire configuration system to be loaded merely to validate its syntax or basic behavior.

Validation MUST use the native runtime and appropriate tooling for the target shell.

2.8 Clear configuration ownership

Each module MUST have a defined configuration responsibility.

Shell Config owns shell-level behavior. It does not become the authoritative manager for operating systems, external applications, package management, or unrelated application configuration.

3. Module Architecture

The architecture separates shell configuration into logical responsibilities.

These categories describe architectural roles. They do not require a fixed number of directories or files.

3.1 Core modules

Core modules provide essential shell configuration.

Examples include:

- Environment initialization.
- PATH management.
- Shell capability detection.
- Core interactive settings.
- Shell-level utilities required by other modules.

Core modules MUST NOT depend on optional external applications.

A failure in one core module SHOULD be distinguishable from an optional integration failure.

3.2 Feature modules

Feature modules provide optional shell functionality.

Examples include:

- Navigation helpers.
- Search and filtering helpers.
- Git-related shell functions.
- Development workflow helpers.
- Interactive command enhancements.

Feature modules MAY depend on other internal modules or optional external capabilities.

A feature module MUST verify its prerequisites before initialization and MUST NOT introduce unnecessary dependencies into unrelated functionality.

3.3 Integration modules

Integration modules connect shell functionality with external applications.

Examples include:

- "fzf"
- "starship"
- "zoxide"
- "direnv"
- "yazi"

These examples are illustrative. They do not establish a mandatory application list or dependency requirement.

An integration module MUST:

1. Detect whether the required executable is available.
2. Verify that the current shell supports the required integration.
3. Check relevant execution-context requirements.
4. Use the application's supported shell initialization mechanism.
5. Avoid installing, downloading, or updating the application.
6. Handle missing dependencies and initialization failures safely.
7. Avoid changing unrelated shell behavior.
8. Provide useful diagnostics when appropriate.

Integration modules MUST remain isolated from core configuration.

3.4 Platform-specific modules

Platform-specific modules provide behavior that depends on the operating system or execution environment.

Examples include:

- Windows-specific behavior.
- Linux-specific behavior.
- macOS-specific behavior.
- WSL-specific compatibility.
- Environment-specific path handling.

Platform-specific behavior SHOULD remain isolated from portable shell functionality.

The implementation MUST distinguish between environments that have different runtime characteristics. For example, Windows-native PowerShell, PowerShell on Linux, WSL, MSYS2, and Git Bash MUST NOT be treated as interchangeable environments.

Platform-specific modules MUST use documented capability checks rather than relying exclusively on operating system names.

3.5 Diagnostic modules

Diagnostic modules provide visibility into configuration state.

Examples include:

- Configuration status.
- Runtime capability checks.
- Module availability.
- Integration diagnostics.
- Startup troubleshooting.

Diagnostic functionality MUST NOT silently modify the user's environment.

Diagnostic commands SHOULD report actionable information without producing unnecessary output during ordinary shell startup.

3.6 Validation resources

Validation resources support syntax checks, module tests, integration tests, and regression testing.

They SHOULD follow the organization of the corresponding shell implementations.

Validation resources MUST NOT introduce a generic execution layer that obscures shell-specific behavior.

4. Module Organization

The repository MUST maintain a clear separation between shell-specific implementations and shared documentation or validation resources.

The following structure is a proposed logical layout:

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

This structure is illustrative. It does not represent the current repository tree or authorize implementation directories before their design has been reviewed.

The final directory structure MUST be documented and approved before implementation.

4.1 Shell-specific directories

Each shell directory MUST contain only implementation files relevant to that shell.

The following requirements apply:

Shell| Implementation requirement
Bash| Bash-compatible syntax and native configuration conventions
Zsh| Zsh-compatible syntax and native configuration conventions
Fish| Fish syntax and native configuration conventions
PowerShell 7+| PowerShell 7+ syntax and native configuration conventions
Nushell| Nushell syntax and native configuration conventions

A module MUST NOT be placed in a shell directory if it cannot execute in that shell's supported runtime.

Shell-specific implementations MAY provide equivalent capabilities without sharing identical internal structures.

4.2 Shared resources

The shared directory is reserved for resources that genuinely apply across multiple shells.

Examples include:

- Architecture documentation.
- Module design specifications.
- Validation metadata.
- Cross-shell compatibility information.

Shared resources MUST NOT become a location for shell-specific executable code written in a generic or ambiguous format.

Shared metadata MAY describe common requirements, but executable behavior MUST remain native to the target shell.

4.3 Test organization

Tests SHOULD follow the organization of their corresponding implementations.

Each supported shell MUST have a clearly identifiable validation area.

Cross-shell tests SHOULD verify shared architectural requirements without assuming that all shells implement identical behavior.

Tests MUST identify the shell and runtime environment they validate.

5. Module Naming

Module names MUST be descriptive, consistent, and easy to identify.

Use lowercase names with hyphens for logical module names where the target shell's naming conventions allow them.

Examples include:

- "environment"
- "path"
- "navigation"
- "git"
- "completion"
- "prompt"
- "fzf"
- "zoxide"
- "diagnostics"

Shell-native file extensions and naming conventions MUST be preserved.

Shell| Typical file extension| Implementation convention
Bash| ".bash" or ".sh"| Bash-compatible scripts
Zsh| ".zsh"| Zsh-native scripts
Fish| ".fish"| Fish functions and configuration
PowerShell 7+| ".ps1"| PowerShell scripts and modules
Nushell| ".nu"| Nushell scripts and modules

A shared logical module name does not imply identical APIs, file names, loading mechanisms, or internal structures.

Module names SHOULD communicate responsibility rather than implementation details.

6. Module Contract

Every implemented module MUST have a clearly defined responsibility and expected behavior.

At minimum, its documentation SHOULD identify the following attributes:

Attribute| Description
Name| Logical module name
Shell| Target shell
Purpose| Primary responsibility
Dependencies| Required shell capabilities and external tools
Loading condition| When the module should be initialized
Execution context| Interactive, non-interactive, login, or other applicable contexts
Side effects| Environment or session changes
Failure behavior| Expected behavior when initialization fails
Validation| Syntax and behavior checks

This contract is conceptual. It does not require every shell to implement an identical metadata format.

6.1 Responsibility

A module MUST have one primary responsibility.

For example, an environment module SHOULD manage shell session variables and MUST NOT install applications or modify unrelated application configuration.

Modules SHOULD be split when they accumulate unrelated responsibilities or become difficult to validate independently.

6.2 Dependencies

Dependencies MUST be explicit.

A module SHOULD distinguish between:

- Required shell capabilities.
- Optional shell capabilities.
- Required external executables.
- Optional external executables.
- Platform-specific requirements.
- Internal module dependencies.

A required dependency MUST be justified by the module's responsibility.

A missing optional dependency MUST NOT cause unrelated modules to fail.

6.3 Loading conditions

Modules MUST document when they should be initialized.

Loading conditions MAY include:

- Target shell.
- Operating system or execution environment.
- Interactive or non-interactive context.
- Login or non-login context.
- Executable availability.
- Required shell capabilities.

A module MUST NOT assume that all shell sessions have the same execution context.

6.4 Side effects

Modules MUST document meaningful side effects.

Examples include:

- Adding an executable directory to "PATH".
- Defining shell functions.
- Creating aliases or abbreviations.
- Registering completion handlers.
- Configuring interactive prompt behavior.
- Setting session environment variables.

Modules MUST avoid unexpected persistent changes.

Session-level changes MUST be distinguishable from persistent configuration changes.

7. Module Loading

Module loading MUST be predictable and shell-native.

Each shell MUST use its native entry points and initialization mechanisms.

The project MUST NOT require a single shared loader implementation across all five shells.

7.1 Logical loading sequence

The logical initialization sequence SHOULD follow this order:

1. Determine the current shell and execution context.
2. Detect the operating system and relevant platform capabilities.
3. Initialize essential environment settings.
4. Configure executable search paths.
5. Load core shell behavior.
6. Load eligible feature modules.
7. Initialize available external tool integrations.
8. Configure interactive behavior.
9. Expose diagnostic functionality.

This sequence describes architectural dependencies rather than a mandatory execution order for every shell.

Each implementation MUST respect its shell's native startup lifecycle.

For details, see "Startup Lifecycle" (./startup-lifecycle.md).

7.2 Dependency ordering

A module MUST NOT load before its required dependencies are available.

For example, an integration module that requires an executable directory in "PATH" MUST initialize after the relevant PATH configuration.

Dependency ordering MUST be explicit rather than accidental.

Modules SHOULD avoid circular dependencies.

Where two modules require each other, their responsibilities and initialization requirements MUST be reviewed and redesigned.

7.3 Conditional loading

Modules MUST check their prerequisites before initialization.

Conditional loading SHOULD account for:

- Current shell.
- Operating system and execution environment.
- Interactive or non-interactive execution.
- Login or non-login execution where relevant.
- Required executable availability.
- Required shell capabilities.
- User configuration or explicit enablement settings.

A module MUST NOT initialize merely because its file exists.

7.4 Failure isolation

An optional module failure MUST NOT prevent unrelated modules from loading.

Failures MUST be handled in a way that preserves useful diagnostics without hiding important errors.

Core configuration failures SHOULD be distinguishable from optional feature and integration failures.

Error handling MUST preserve meaningful exit status and shell behavior.

7.5 Native loading mechanisms

Each shell MUST use its supported loading mechanisms.

Examples include:

- Bash "source" or the "." command.
- Zsh "source" or the "." command.
- Fish "source" and native function autoloading.
- PowerShell dot-sourcing and native module import mechanisms.
- Nushell "source", "use", and native module mechanisms.

These mechanisms are not interchangeable. Implementations MUST follow the target shell's semantics.

8. Shell Execution Context

Shell configuration MUST distinguish between interactive and non-interactive execution.

It MUST also account for login and non-login startup behavior where relevant.

8.1 Interactive shells

Interactive configuration MAY include:

- Prompt initialization.
- Command-line completion.
- Interactive key bindings.
- Navigation helpers.
- Interactive search tools.
- User-facing aliases.
- Command-line widgets.

These features MUST NOT be initialized unnecessarily in non-interactive sessions.

Interactive modules SHOULD be loaded only when their required capabilities are available.

8.2 Non-interactive shells

Non-interactive shells SHOULD receive only the environment and functionality required by their execution context.

They MUST NOT automatically initialize expensive interactive integrations.

Configuration MUST avoid unexpected output that can interfere with:

- Shell scripts.
- Command substitution.
- Automation.
- Remote command execution.
- Build and deployment processes.

Non-interactive startup SHOULD remain minimal and predictable.

8.3 Login and non-login shells

Login and non-login shell behavior MUST be documented for each supported shell.

Environment initialization MUST avoid duplicate execution when startup files are chained or sourced more than once.

The implementation MUST respect each shell's native startup behavior rather than imposing an artificial cross-shell startup model.

8.4 Execution-context validation

Validation MUST cover applicable execution contexts.

At minimum, the project SHOULD distinguish:

- Interactive login sessions.
- Interactive non-login sessions.
- Non-interactive login sessions where supported.
- Non-interactive non-login sessions.
- Script execution.
- Remote command execution where relevant.

The exact test matrix MUST reflect each shell's native startup behavior.

9. Environment and PATH Modules

Environment configuration SHOULD remain separate from unrelated interactive functionality.

The requirements in this section complement "Environment Management" (./environment-management.md).

9.1 Environment variables

Environment modules MAY define shell session variables required by the user's environment.

They MUST:

- Avoid overwriting user-defined values without an explicit policy.
- Use platform-appropriate values.
- Avoid exposing secrets or credentials.
- Avoid persistent system modifications.
- Document non-obvious variables.
- Preserve existing values when the intended behavior requires it.

Variables MUST use the target shell's native environment semantics.

9.2 PATH management

PATH configuration MUST be safe and predictable.

The implementation SHOULD:

- Check whether a directory exists when appropriate.
- Avoid adding the same directory repeatedly.
- Preserve existing entries.
- Respect platform-specific path conventions.
- Avoid assuming that a particular package manager owns executable locations.
- Avoid hardcoded machine-specific paths.
- Preserve the distinction between session-level and persistent configuration.

Each shell MUST use its native representation and manipulation mechanisms.

The implementation MUST NOT assume that every shell represents PATH as the same data type.

9.3 Environment initialization

Environment initialization MUST follow the shell's startup lifecycle.

It SHOULD run only in the contexts where its variables are required.

Non-interactive execution MUST NOT depend on interactive-only initialization.

9.4 Environment ownership

Shell Config may configure session-level environment variables and PATH entries required for shell behavior.

It MUST NOT become the authoritative manager for operating system configuration, package installation, or application-specific configuration.

10. External Tool Integrations

External tools MUST be integrated through optional, isolated modules.

The requirements in this section complement "External Tool Integration" (./external-tool-integration.md).

10.1 Executable detection

Before invoking an external tool, its integration module MUST determine whether the executable is available.

The implementation MUST use the target shell's native executable-discovery mechanism.

Executable detection MUST distinguish external applications from shell functions, aliases, built-ins, or other command-resolution results when that distinction matters.

A module MUST NOT assume that an application is installed merely because another project supports or references it.

10.2 Capability detection

Executable availability alone does not guarantee that an integration can run.

The module MUST verify the shell capabilities and execution context required by the integration.

Where applicable, it SHOULD check:

- Supported shell integration.
- Application version.
- Required command-line options.
- Required environment variables.
- Interactive session requirements.
- Platform compatibility.

Capability checks SHOULD be limited to what the integration actually needs.

10.3 Initialization

When an application provides an official shell initialization mechanism, the integration SHOULD use that supported mechanism.

The integration MUST NOT reproduce the application's internal initialization logic unless a documented technical reason justifies doing so.

Initialization commands MUST be invoked safely and only in applicable execution contexts.

10.4 Configuration ownership

Shell Config owns the shell-side integration only.

For example:

- Shell Config may initialize "zoxide" for a supported shell.
- Shell Config may configure "fzf" shell key bindings when supported.
- Shell Config may initialize "starship" for interactive prompts.

This does not make Shell Config responsible for installing these applications, updating them, or owning their native configuration files.

10.5 Missing dependencies

When an optional executable is unavailable:

- The integration MUST be skipped safely.
- The rest of shell initialization MUST continue.
- Diagnostics SHOULD explain that the integration is unavailable.
- The configuration MUST NOT attempt an automatic installation.
- The module MUST NOT create misleading success states.

10.6 Integration failures

If initialization fails, the module SHOULD report a useful diagnostic when appropriate.

Failure handling MUST avoid breaking the entire shell unless the failed capability is explicitly required by an approved design decision.

An integration failure MUST NOT silently disable unrelated modules.

10.7 Integration configuration

Integration modules MAY configure shell-side environment variables, functions, completions, key bindings, and prompt hooks.

They MUST NOT modify unrelated application configuration files.

Configuration behavior MUST be documented and MUST preserve user-controlled settings where applicable.

11. Functions, Aliases, and Completions

Shell functions, aliases, and completions MUST follow the native conventions of their target shells.

11.1 Functions

Functions MUST have clear names and responsibilities.

They SHOULD:

- Use shell-native argument handling.
- Preserve meaningful exit codes.
- Avoid unexpected global state changes.
- Handle missing dependencies.
- Provide useful error messages.
- Avoid shadowing important native commands without explicit justification.
- Document non-obvious behavior.

Functions MUST NOT rely on syntax or runtime behavior from another shell.

11.2 Aliases

Aliases SHOULD be used for simple command substitutions.

Complex behavior SHOULD be implemented through functions or shell-native commands rather than long or fragile aliases.

The project MUST avoid unnecessary overrides of common native commands.

Alias definitions SHOULD be consistent with the target shell's naming and precedence rules.

11.3 Completions

Completion configuration MUST use the target shell's supported completion mechanisms.

Completion initialization SHOULD be conditional on the required application and shell capabilities.

A missing optional completion provider MUST NOT break shell startup.

Completion modules SHOULD remain separate from unrelated interactive configuration.

12. Prompt and Interactive Modules

Prompt configuration MUST remain separate from core environment initialization.

Prompt integrations SHOULD:

- Initialize only in interactive sessions.
- Detect the selected prompt provider.
- Avoid conflicting prompt implementations.
- Preserve a usable fallback when an optional prompt tool is unavailable.
- Avoid unnecessary startup work.
- Respect shell-native prompt configuration behavior.

The project MUST NOT initialize multiple competing prompt providers without an explicit configuration policy.

Interactive enhancements such as key bindings, command-line widgets, and terminal-specific behavior MUST be isolated from non-interactive configuration.

A missing interactive enhancement MUST NOT prevent the shell from providing a usable command-line session.

13. Idempotency and State Management

Module initialization SHOULD be idempotent.

Repeated initialization MUST NOT unnecessarily:

- Duplicate PATH entries.
- Redefine conflicting functions or aliases.
- Register duplicate event handlers.
- Reinitialize expensive integrations.
- Create persistent files.
- Modify unrelated application settings.
- Accumulate unnecessary session state.

Where a shell does not provide a native idempotency mechanism, the implementation SHOULD use a simple and documented approach appropriate to that shell.

Modules MUST NOT introduce a shared state mechanism solely to force identical behavior across different shells.

State MUST be limited to the scope required by the module.

Persistent state MUST NOT be created during ordinary startup unless an approved requirement explicitly justifies it.

14. Performance Requirements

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
- Avoid repeatedly evaluating expensive capability checks.

Startup performance MUST be measured and evaluated using the native shell runtime.

Measurements SHOULD distinguish between:

- Initial startup.
- Repeated startup.
- Interactive startup.
- Non-interactive startup.
- Startup with optional integrations enabled.
- Startup with optional integrations unavailable.

The project SHOULD establish measurable startup targets after baseline measurements are available.

No unverified startup-time target is established by this document.

15. Security Requirements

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
- Avoid unsafe command construction.
- Respect filesystem permissions.

Modules MUST treat environment variables, executable paths, command output, and externally supplied configuration as potentially untrusted input where appropriate.

Shell-specific security behavior MUST be validated using the appropriate native tools.

16. Testing Requirements

Every implemented module MUST have appropriate validation.

Validation MUST reflect the target shell, supported runtime versions, and applicable execution contexts.

16.1 Static validation

At minimum, CI SHOULD validate shell syntax using native tools.

Shell| Validation
Bash| "bash -n"
Zsh| "zsh -n"
Fish| "fish --no-execute"
PowerShell 7+| Native PowerShell parser validation
Nushell| Native parser validation

The exact commands and supported runtime versions MUST be documented in the testing architecture.

Static validation MUST NOT be presented as proof of runtime correctness.

16.2 Module tests

Tests SHOULD verify:

- Expected module behavior.
- Dependency detection.
- Missing executable handling.
- Conditional loading.
- Error isolation.
- Idempotency.
- Platform-specific behavior.
- Non-interactive safety.
- Environment preservation.
- Correct failure reporting.

Tests SHOULD isolate module behavior from unrelated configuration where practical.

16.3 Integration tests

Integration tests SHOULD verify that modules work correctly with their intended shell entry points and supported external tools.

Tests MUST NOT require every optional application to be installed on every CI runner.

Where practical, missing-dependency and incompatible-version scenarios SHOULD be tested explicitly.

Integration tests MUST distinguish between failures in Shell Config and failures in external applications.

16.4 Regression tests

Fixes for module loading, startup behavior, environment handling, and integration failures SHOULD include regression tests.

A previously fixed failure MUST NOT be reintroduced through an unrelated module change.

Regression tests SHOULD identify the affected shell and execution context.

16.5 Platform validation

Platform-specific behavior MUST be validated in the environments it claims to support.

Validation MUST distinguish between:

- Linux.
- macOS.
- Windows-native environments.
- WSL.
- MSYS2.
- Git Bash.

Support claims MUST be backed by actual validation evidence.

17. Documentation Requirements

Every significant module SHOULD have documentation describing:

- Its purpose.
- Supported shells.
- Dependencies.
- Initialization conditions.
- Execution contexts.
- Configuration behavior.
- Side effects.
- Failure behavior.
- Security considerations.
- Validation requirements.

Module documentation MUST distinguish between required and optional functionality.

Architecture documentation MUST remain consistent with the implemented module structure.

Documentation MUST NOT describe proposed functionality as implemented functionality.

Changes to module responsibilities, dependencies, loading conditions, or public behavior SHOULD include corresponding documentation updates.

18. Architectural Constraints

The following constraints are mandatory:

1. The five official shells remain the project's supported scope.
2. Shell implementations MUST remain native to their respective runtimes.
3. Optional integrations MUST remain isolated from core configuration.
4. Shell startup MUST NOT install, update, or download software.
5. Non-interactive shells MUST NOT load unnecessary interactive features.
6. External tool configuration ownership MUST remain outside Shell Config, except for shell-side integration behavior.
7. Platform-specific behavior MUST remain isolated from portable functionality where practical.
8. Module dependencies and loading conditions MUST be explicit.
9. Module initialization MUST avoid unnecessary persistent changes.
10. Repeated initialization MUST NOT produce avoidable duplicate state.
11. Module validation MUST use the target shell's native runtime.
12. Proposed architecture MUST NOT be represented as implemented functionality without supporting evidence.

These constraints apply to all current and future module implementations.

19. Architectural Decisions Requiring Review

The following decisions MUST be reviewed before implementation where they materially affect the architecture:

- Final shell-specific directory structure.
- Module naming and file organization.
- Core module boundaries.
- Feature module boundaries.
- Integration enablement and disablement policy.
- Shell startup entry points.
- Shared metadata requirements.
- Module validation strategy.
- Cross-platform test coverage.
- Startup performance targets.
- Diagnostic behavior and reporting conventions.

A decision that changes module responsibilities or introduces a new dependency MUST be documented before implementation.

The project SHOULD prefer the simplest native solution that satisfies the documented requirements.

20. Acceptance Criteria

The module architecture is considered ready for implementation when:

- [ ] The five supported shells have clearly defined implementation boundaries.
- [ ] Module responsibilities are documented.
- [ ] Core, feature, integration, platform-specific, and diagnostic responsibilities are distinguishable.
- [ ] Shell-native implementation requirements are established.
- [ ] Module dependencies and loading conditions are explicit.
- [ ] Interactive and non-interactive behavior is defined.
- [ ] Login and non-login startup considerations are documented.
- [ ] Environment and PATH responsibilities are defined.
- [ ] External tool integrations remain optional and isolated.
- [ ] Failure handling preserves unrelated shell functionality.
- [ ] Idempotency and state management requirements are established.
- [ ] Security and performance requirements are documented.
- [ ] Validation requirements cover all five shells.
- [ ] The proposed repository structure has been reviewed.
- [ ] Related architecture documents are consistent with this specification.

Implementation readiness does not mean that the modules have already been implemented or validated.

21. Related Architecture Documents

This document should be read alongside the following architecture specifications:

- "Architecture Overview" (./overview.md)
- "System Architecture" (./architecture.md)
- "Repository Boundaries" (./repository-boundaries.md)
- "Configuration Contract" (./configuration-contract.md)
- "Startup Lifecycle" (./startup-lifecycle.md)
- "Shell and Platform Support" (./shell-support.md)
- "Environment Management" (./environment-management.md)
- "External Tool Integration" (./external-tool-integration.md)

Each document defines a separate architectural concern. Together, they establish the design requirements for HETFS Shell Config.

---

<div align="center">HETFS LTD. — Code for a Brighter Future

Same workflow. Same muscle memory. Any OS.

</div>
