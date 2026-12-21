Configuration Contract

<div align="center">Predictable initialization. Explicit ownership. Safe configuration.

</div>---

Table of Contents

1. "Purpose" (#1-purpose)
2. "Configuration Principles" (#2-configuration-principles)
3. "Configuration Ownership" (#3-configuration-ownership)
4. "Configuration Entry Points" (#4-configuration-entry-points)
5. "Configuration Module Contract" (#5-configuration-module-contract)
6. "Environment Management Contract" (#6-environment-management-contract)
7. "Optional Integration Contract" (#7-optional-integration-contract)
8. "Functions, Aliases, and Command Overrides" (#8-functions-aliases-and-command-overrides)
9. "Prompt and Interactive Behavior" (#9-prompt-and-interactive-behavior)
10. "Configuration Deployment Contract" (#10-configuration-deployment-contract)
11. "Error Handling and Diagnostics" (#11-error-handling-and-diagnostics)
12. "Performance Contract" (#12-performance-contract)
13. "Security Contract" (#13-security-contract)
14. "Validation Requirements" (#14-validation-requirements)
15. "Architectural Constraints" (#15-architectural-constraints)
16. "Future Configuration Decisions" (#16-future-configuration-decisions)
17. "Acceptance Criteria" (#17-acceptance-criteria)

---

1. Purpose

This document defines the configuration contract for HETFS Shell Config.

It establishes the rules governing how configuration components are organized, initialized, integrated, validated, and maintained across the five officially supported shells:

- "Bash" (https://www.gnu.org/software/bash/)
- "Fish" (https://fishshell.com/)
- "Nushell" (https://www.nushell.sh/)
- "PowerShell 7+" (https://github.com/PowerShell/PowerShell)
- "Zsh" (https://www.zsh.org/)

The contract establishes consistent architectural requirements without compromising native shell behavior.

Each shell implementation MUST use its native configuration language, runtime semantics, and initialization mechanisms.

The contract covers:

- Configuration ownership and boundaries.
- Native shell entry points.
- Module responsibilities and dependencies.
- Environment and PATH management.
- Optional external tool integrations.
- Functions, aliases, and command behavior.
- Prompt and interactive configuration.
- Configuration deployment.
- Error handling and diagnostics.
- Performance, security, and validation requirements.

This document defines required behavior and architectural constraints. It does not claim that proposed configuration components or deployment functionality have already been implemented.

2. Configuration Principles

Every configuration component MUST follow these principles.

2.1 Native configuration

Each shell MUST use its own configuration language, runtime behavior, and initialization mechanisms.

Configuration MUST NOT depend on another shell's runtime or syntax.

Shared architectural requirements MAY guide implementations, but they MUST NOT force identical internal structures or APIs across shells.

2.2 Explicit ownership

Every configuration component maintained by this repository MUST have a clearly defined purpose and ownership boundary.

Shell Config MUST distinguish between:

- Shell-native configuration maintained by the project.
- Existing user-owned configuration.
- Configuration maintained by external applications.

The project MUST NOT assume ownership of configuration assets outside its documented scope.

2.3 Predictable initialization

Configuration loading MUST follow a documented initialization contract.

Startup behavior MUST NOT depend on:

- Network access.
- Package installation.
- Package updates.
- Unrelated external services.
- Undocumented machine-specific state.

2.4 Safe execution

Configuration MUST avoid destructive operations, unnecessary environment changes, and unexpected command execution.

Normal shell startup MUST NOT perform persistent system modifications.

2.5 Modular design

Configuration responsibilities MUST be separated into logical modules with explicit dependencies and loading conditions.

A module MUST have a clearly defined responsibility and failure behavior.

2.6 Graceful degradation

Optional functionality MUST NOT become a requirement for normal shell operation.

Missing optional executables, unsupported capabilities, and optional integration failures MUST NOT prevent unrelated configuration from loading.

2.7 Idempotent behavior

Repeated initialization MUST NOT introduce unnecessary state changes.

Configuration SHOULD avoid duplicate PATH entries, repeated event registration, conflicting definitions, and unnecessary integration initialization.

2.8 Cross-platform awareness

Configuration MUST account for differences between supported operating systems and execution environments.

Implementations MUST use native shell capabilities and appropriate platform detection rather than assuming identical behavior across environments.

3. Configuration Ownership

Ownership defines which component is responsible for maintaining a configuration asset.

The project recognizes three ownership categories.

Ownership category| Responsibility
Shell Config-owned| Native shell configuration maintained by this repository
User-owned| Existing personal configuration outside repository ownership
External tool-owned| Configuration maintained by an external application or tool

3.1 Shell Config-owned configuration

Shell Config MAY maintain:

- Shell-specific initialization components.
- Shell functions and aliases.
- Shell options.
- Completion configuration.
- Key bindings.
- Shell-specific environment initialization.
- Prompt initialization.
- Optional external tool initialization.
- Shell-specific validation and diagnostic components.

These assets MUST remain within the documented scope of the repository.

3.2 User-owned configuration

Existing user configuration remains user-owned unless an explicit ownership decision establishes otherwise.

The project MUST NOT:

- Silently overwrite existing user configuration.
- Delete unrelated configuration.
- Replace user-defined functions or aliases without a documented policy.
- Modify files outside its declared deployment scope.
- Assume that an existing configuration file is safe to replace.
- Treat the presence of a configuration file as permission to manage it.

Where deployment functionality is provided, ownership and conflict-resolution rules MUST be explicit.

3.3 External tool configuration

External applications retain ownership of their native configuration formats and behavior.

Shell Config MAY initialize an external application's shell integration without taking ownership of its native configuration files.

For example, initializing "fzf" does not grant Shell Config ownership of "fzf" options, themes, or application-specific settings.

The following activities remain outside normal shell configuration initialization:

- Installing external applications.
- Updating external applications.
- Managing external application packages.
- Maintaining external application configuration files.
- Replacing an application's native configuration mechanisms.

3.4 Ownership boundaries

A configuration component MUST NOT assume responsibility for an asset simply because it interacts with that asset.

Shell Config owns shell-side configuration behavior. External applications retain responsibility for their native configuration, while users retain control over configuration that has not been explicitly assigned to the project.

Ownership changes MUST be documented and reviewed before implementation.

4. Configuration Entry Points

Each supported shell MUST use its native configuration entry points.

The project MUST document:

- Which native entry points it supports.
- Which startup modes apply.
- Which components are loaded.
- Which components are interactive-only.
- Which components are platform-specific.
- Which components are optional.
- How initialization failures are handled.

4.1 Shell-specific initialization

Configuration loading MUST respect native shell startup behavior.

Shell| Initialization considerations
Bash| Login, non-login, interactive, and non-interactive startup
Fish| Native configuration and interactive initialization
Nushell| Environment and configuration initialization
PowerShell 7+| Profile scopes and host-specific initialization
Zsh| Startup file precedence and interactive/login behavior

The project MUST NOT assume that the shells share identical startup sequences or profile semantics.

4.2 Interactive and non-interactive behavior

Interactive functionality MUST NOT be loaded unnecessarily in non-interactive sessions.

Interactive-only functionality includes:

- Prompt initialization.
- Interactive key bindings.
- Command-line fuzzy finding.
- Interactive shell widgets.
- Terminal-specific behavior.
- Interactive completion enhancements.

Environment initialization required by non-interactive commands MUST remain separate from interactive configuration.

4.3 Startup safety

Normal shell startup MUST NOT:

- Install software.
- Update packages.
- Download remote dependencies.
- Execute remote installation scripts.
- Modify unrelated configuration files.
- Perform destructive filesystem operations.
- Require administrative privileges.
- Depend on network connectivity.

Configuration deployment and installation MUST remain separate from runtime initialization.

4.4 Native startup precedence

The implementation MUST respect each shell's native startup file precedence and execution rules.

Configuration MUST NOT introduce duplicate initialization by unnecessarily sourcing the same component through multiple entry points.

Where multiple startup entry points are supported, their responsibilities and relationships MUST be documented.

5. Configuration Module Contract

Modules are the primary units of configuration organization.

Each module MUST have a defined responsibility, explicit dependencies, and predictable initialization behavior.

5.1 Required module documentation

Every independently maintained module MUST document the following attributes:

Attribute| Description
Name| Logical module identifier
Responsibility| Primary functionality provided
Target shell| Supported shell
Platform support| Supported operating systems and environments
Prerequisites| Required executables, capabilities, or configuration
Dependencies| Other modules required for initialization
Initialization mode| Interactive, non-interactive, or both
Loading conditions| Conditions under which the module is initialized
Side effects| Environment or session changes
Failure behavior| Expected behavior when initialization fails
Validation| Tests required to verify the module

The documentation MAY be maintained in individual module documentation or a shared specification.

The contract does not require a common metadata format across all shells.

5.2 Module independence

Modules SHOULD remain independently maintainable and MUST NOT depend on unrelated functionality.

Examples:

- Completion MUST NOT require prompt initialization.
- Directory navigation MUST NOT require fuzzy finding.
- Prompt initialization MUST NOT require a file manager.
- Core environment initialization MUST NOT require optional tool integrations.

A module MUST declare dependencies when its behavior genuinely requires another component.

5.3 Module loading

Modules MUST be loaded only when their prerequisites are satisfied.

The loading mechanism MUST:

- Use native shell capabilities.
- Preserve predictable initialization order.
- Avoid circular dependencies.
- Prevent accidental cross-shell loading.
- Respect execution-context requirements.
- Handle unavailable optional modules safely.

The exact loading implementation MUST remain shell-specific.

5.4 Module failure behavior

Failure behavior MUST reflect the module's responsibility.

Module type| Required failure behavior
Required core configuration| Report the failure and preserve a safe shell state where possible
Optional feature| Skip or disable the affected functionality
Optional integration| Skip the integration and continue initialization
Unsupported platform feature| Skip the unsupported behavior
Missing optional executable| Continue without the integration
Invalid module configuration| Report the configuration error

Optional failures MUST NOT prevent unrelated shell configuration from loading.

5.5 Module side effects

Modules MUST document meaningful side effects.

Examples include:

- Defining functions and aliases.
- Registering event handlers.
- Changing session environment variables.
- Adding executable directories to PATH.
- Registering completion providers.
- Configuring prompt behavior.

Modules MUST avoid unexpected persistent changes.

6. Environment Management Contract

Environment initialization establishes the variables and executable search paths required by shell configuration.

It MUST follow the requirements in "Environment Management" (./environment-management.md).

6.1 Environment variables

Environment variable management MUST:

- Preserve existing values unless an explicit override is documented.
- Avoid unnecessary variable creation.
- Avoid conflicting assignments.
- Use platform-appropriate values.
- Document variables introduced by the project.
- Avoid exposing secrets or sensitive information.
- Respect the target shell's native environment semantics.

An intentional override MUST have a documented purpose and predictable behavior.

6.2 PATH management

PATH modifications MUST be safe and predictable.

The implementation MUST:

- Preserve existing entries.
- Avoid duplicate entries.
- Respect platform-specific path separators and representations.
- Avoid hardcoded user-specific directories.
- Check directory availability where appropriate.
- Avoid unnecessary filesystem operations.
- Avoid assuming a particular package manager owns executable locations.

PATH modifications MUST NOT silently remove user-defined entries.

Each shell MUST use its native PATH representation and manipulation mechanisms.

The implementation MUST NOT assume that every shell represents PATH as the same data type.

6.3 Environment scope

Environment changes SHOULD remain scoped to the current shell process and its child processes.

Persistent system-level or user-level changes are outside normal shell initialization.

Any persistent environment modification MUST be handled through an explicitly documented deployment mechanism and MUST NOT occur implicitly during startup.

6.4 Environment preservation

Configuration MUST NOT unexpectedly modify:

- Existing user environment variables.
- Native shell environment behavior.
- Unrelated executable search paths.
- Application-specific environment settings.
- Environment values required by existing automation.

Any intentional modification MUST be documented and validated.

6.5 Execution-context requirements

Environment initialization MUST respect the shell's startup lifecycle.

Configuration required by non-interactive commands MUST NOT depend on interactive-only initialization.

Repeated startup or sourcing MUST NOT introduce duplicate environment state.

7. Optional Integration Contract

External applications are optional integration targets.

Their installation, updates, and native configuration management remain outside normal shell initialization.

7.1 Integration prerequisites

Every integration MUST define:

- Executable name.
- Supported shells.
- Supported operating systems and environments.
- Required version or capability.
- Initialization command or mechanism.
- Required execution context.
- Configuration ownership.
- Failure behavior.
- Validation requirements.

An integration MUST NOT be treated as available solely because its executable is present.

7.2 Executable discovery

Before invoking an external tool, configuration MUST verify that its executable is available.

Detection MUST:

- Use native shell discovery mechanisms.
- Avoid hardcoded installation paths.
- Account for platform differences.
- Handle missing executables safely.
- Avoid repeated expensive discovery operations.
- Distinguish external executables from aliases, functions, or built-ins where necessary.

7.3 Capability detection

Executable availability does not guarantee that an integration is compatible.

Where applicable, the integration MUST verify:

- Shell compatibility.
- Application version.
- Required command-line options.
- Required environment variables.
- Interactive session requirements.
- Platform compatibility.

Capability checks SHOULD remain limited to the requirements of the integration.

7.4 Initialization

External tool initialization MUST follow the application's documented shell integration mechanism.

The project MUST NOT assume that all applications use the same initialization strategy.

Initialization MUST:

- Use the target shell's native mechanisms.
- Run only in applicable execution contexts.
- Avoid unnecessary subprocesses.
- Avoid modifying unrelated shell behavior.
- Handle initialization failures safely.

7.5 Missing integrations

When an optional tool is unavailable, configuration MUST:

- Skip its initialization.
- Preserve normal shell functionality.
- Avoid automatic installation.
- Avoid unnecessary error output.
- Provide diagnostics when useful.

A missing optional executable MUST NOT prevent unrelated configuration modules from loading.

7.6 Integration isolation

Each integration MUST operate independently.

A failure in one optional integration MUST NOT prevent unrelated integrations or core configuration from loading.

7.7 Integration configuration ownership

Shell Config MAY configure shell-side integration behavior, including:

- Initialization functions.
- Shell environment variables required by the integration.
- Completion registration.
- Key bindings.
- Prompt hooks.

Shell Config MUST NOT assume ownership of the external application's native configuration files or lifecycle.

8. Functions, Aliases, and Command Overrides

Shell functions and aliases MUST have clear responsibilities and follow the native conventions of their target shells.

8.1 Naming

Project-defined functions and aliases SHOULD follow documented naming conventions.

Names MUST avoid unnecessary collisions with:

- Native shell commands.
- Common system utilities.
- Existing shell functions.
- Common external application commands.

The project SHOULD prefer descriptive names over unnecessary command abbreviations.

8.2 Native command preservation

The project MUST NOT override native commands without a documented reason.

Any intentional override MUST define:

- Its purpose.
- Its expected behavior.
- Its portability limitations.
- Its interaction with the original command.
- Its validation requirements.

The project SHOULD prefer additional functions or clearly named aliases over replacing common native commands.

8.3 Function behavior

Functions SHOULD:

- Have a clearly defined purpose.
- Use native argument handling.
- Validate required arguments.
- Preserve meaningful exit codes.
- Avoid unnecessary global state.
- Handle missing dependencies.
- Provide useful error messages.
- Document meaningful side effects.

Functions MUST NOT rely on syntax or runtime behavior from another shell.

8.4 Alias restrictions

Aliases SHOULD be used for simple command substitutions.

Complex behavior MUST use functions or native shell constructs appropriate to the target shell.

Aliases MUST NOT introduce fragile command chains or unexpected argument handling.

8.5 Completions

Completion configuration MUST use the target shell's supported completion mechanisms.

Completion initialization SHOULD be conditional on the required application and shell capabilities.

A missing optional completion provider MUST NOT break shell startup.

9. Prompt and Interactive Behavior

Prompt configuration is an optional interactive capability.

It MUST remain separate from core environment initialization.

9.1 Prompt initialization

Prompt initialization MUST:

- Run only in appropriate interactive contexts.
- Detect executable availability.
- Verify required shell capabilities.
- Avoid assuming a specific terminal emulator.
- Preserve documented user preferences.
- Fail safely when the prompt engine is unavailable.
- Avoid unnecessary startup work.

9.2 Prompt provider selection

The configuration MUST define how prompt providers are selected.

The project MUST NOT initialize multiple competing prompt providers without an explicit configuration policy.

When an optional prompt provider is unavailable, the shell MUST retain a usable native or configured fallback.

9.3 Key bindings

Key bindings MUST respect native shell behavior.

Configuration MUST avoid unnecessary conflicts with existing bindings and MUST document intentional changes.

Interactive key bindings MUST NOT be initialized in non-interactive sessions.

9.4 Terminal compatibility

Interactive configuration MUST NOT assume that all terminals support identical capabilities.

Terminal-specific behavior MUST be detected or explicitly documented.

Unsupported terminal features MUST degrade gracefully.

9.5 Interactive isolation

Prompt initialization, key bindings, command-line widgets, and other interactive enhancements MUST remain isolated from environment initialization required by non-interactive sessions.

10. Configuration Deployment Contract

Configuration deployment is separate from normal shell startup.

Where deployment functionality is introduced, it MUST follow an explicit ownership and conflict-resolution model.

10.1 Deployment scope

Deployment MAY manage configuration assets explicitly owned by Shell Config.

It MUST NOT automatically take ownership of unrelated user configuration or external application configuration.

The deployment mechanism MUST document:

- Source locations.
- Destination locations.
- Managed assets.
- Ownership rules.
- Required prerequisites.
- Conflict-resolution behavior.
- Validation requirements.

10.2 Deployment requirements

Deployment MUST:

- Identify the source and destination.
- Validate required prerequisites.
- Check existing configuration.
- Respect file ownership.
- Detect conflicting state.
- Avoid unnecessary writes.
- Preserve unrelated user data.
- Report failures clearly.
- Avoid modifying undeclared destinations.

10.3 Idempotency

Repeated deployment with unchanged inputs MUST NOT introduce unnecessary changes.

Deployment SHOULD avoid rewriting files when their contents are already correct.

Idempotency MUST be verified through automated tests.

10.4 Conflict handling

Existing configuration MUST NOT be overwritten silently.

The deployment mechanism MUST define how it handles:

- Missing destination files.
- Existing managed files.
- Existing unmanaged files.
- Modified managed files.
- Invalid configuration.
- Permission failures.
- Conflicting ownership.

The deployment mechanism MUST preserve user-owned data unless an explicitly authorized operation permits modification.

10.5 Atomicity and recovery

Where deployment replaces or generates files, it SHOULD avoid leaving partially written configuration.

Failure handling SHOULD preserve the previous valid state where practical.

Any recovery behavior MUST be documented and tested.

10.6 Separation from runtime initialization

Normal shell startup MUST NOT perform deployment operations.

Runtime initialization MUST NOT:

- Install software.
- Create or replace persistent configuration files.
- Update managed configuration.
- Resolve deployment conflicts.
- Modify unrelated application settings.

Deployment and runtime initialization MUST remain separate operations.

11. Error Handling and Diagnostics

Configuration errors MUST be understandable and actionable.

11.1 Error categories

Errors SHOULD be classified as:

- Initialization errors.
- Missing prerequisites.
- Unsupported capabilities.
- Invalid configuration.
- Optional feature failures.
- Optional integration failures.
- Environment configuration errors.
- Deployment failures.
- Permission failures.

The classification SHOULD make it clear whether the failure affects core configuration or optional functionality.

11.2 Diagnostic behavior

Diagnostics SHOULD:

- Identify the affected component.
- Explain the failure.
- Provide actionable information.
- Avoid exposing secrets.
- Avoid unnecessary startup noise.
- Distinguish required failures from optional failures.
- Use the target shell's native reporting conventions.

Diagnostics MUST NOT silently modify the user's environment.

11.3 Error isolation

Optional failures MUST remain isolated from unrelated functionality.

Core configuration failures SHOULD be reported clearly.

An error handler MUST NOT suppress important failures merely to make startup appear successful.

11.4 Exit status

Configuration components MUST NOT unexpectedly change the exit status of unrelated shell operations.

Functions and scripts MUST preserve meaningful exit codes.

Where initialization requires handling an error, the implementation MUST use shell-appropriate error handling without introducing unintended changes to the calling session.

11.5 Startup output

Normal startup SHOULD remain quiet.

Configuration MUST NOT produce unexpected output that interferes with:

- Shell scripts.
- Command substitution.
- Automation.
- Remote command execution.
- Build and deployment processes.

12. Performance Contract

Configuration initialization MUST minimize unnecessary work.

The implementation SHOULD avoid:

- Repeated executable discovery.
- Unnecessary external processes.
- Redundant filesystem checks.
- Expensive command substitutions.
- Unnecessary module loading.
- Network-dependent initialization.
- Repeated integration initialization.
- Expensive interactive functionality in non-interactive sessions.

Optional integrations SHOULD initialize only when their prerequisites are satisfied.

12.1 Startup measurement

Performance MUST be measured using the native shell runtime.

Measurements SHOULD distinguish between:

- Initial startup.
- Repeated startup.
- Interactive startup.
- Non-interactive startup.
- Startup with optional integrations enabled.
- Startup with optional integrations unavailable.

12.2 Performance targets

The project SHOULD establish measurable startup targets after baseline measurements are available.

Targets MUST account for shell runtime differences and representative execution environments.

No unverified startup-time target is established by this document.

12.3 Performance regression

Changes that introduce additional startup work SHOULD include measurements or validation evidence.

Performance regressions MUST be investigated before the affected functionality is accepted.

13. Security Contract

Shell configuration is executable code and MUST follow secure implementation practices.

Configuration MUST:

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
- Avoid executing unexpected files from untrusted directories.

13.1 External command execution

External commands MUST be invoked using safe, shell-native argument handling.

Implementations SHOULD avoid constructing executable command strings from untrusted input.

Command output MUST NOT be treated as trusted executable code without an explicit security justification.

13.2 Environment and secrets

Configuration MUST NOT embed credentials, access tokens, passwords, or private keys.

Environment variables containing sensitive values MUST NOT be printed by diagnostics.

Configuration MUST avoid exposing sensitive values through shell history, startup output, or generated files.

13.3 Filesystem safety

Configuration MUST validate filesystem operations where applicable.

It MUST NOT overwrite unrelated files or modify undeclared paths.

Temporary files, where required, MUST be created and handled using secure mechanisms appropriate to the target platform.

13.4 Privilege boundaries

Normal shell initialization MUST NOT require administrative privileges.

Configuration MUST NOT attempt automatic privilege escalation.

Any operation requiring elevated permissions MUST remain outside ordinary startup and have an explicit, documented purpose.

13.5 Security validation

Security-sensitive behavior MUST be validated using native shell tooling and appropriate platform-specific checks.

Security requirements apply to all five supported shells.

14. Validation Requirements

Every implemented configuration component MUST have appropriate validation.

Validation MUST cover syntax, expected behavior, dependencies, execution contexts, and platform-specific requirements where applicable.

14.1 Static validation

CI SHOULD validate shell syntax using native tools.

Shell| Static validation
Bash| "bash -n"
Zsh| "zsh -n"
Fish| "fish --no-execute"
PowerShell 7+| Native PowerShell parser validation
Nushell| Native parser validation

The exact commands and supported runtime versions MUST be documented in the testing architecture.

Static validation MUST NOT be treated as proof of runtime correctness.

14.2 Module validation

Module tests SHOULD verify:

- Expected behavior.
- Dependency detection.
- Missing executable handling.
- Conditional initialization.
- Error isolation.
- Idempotency.
- Environment preservation.
- Failure reporting.
- Platform-specific behavior.
- Non-interactive safety.

Modules SHOULD be validated independently where practical.

14.3 Startup validation

Startup validation SHOULD cover applicable shell execution contexts:

- Interactive login sessions.
- Interactive non-login sessions.
- Non-interactive login sessions where supported.
- Non-interactive non-login sessions.
- Script execution.
- Remote command execution where relevant.

Tests MUST reflect the native startup behavior of each shell.

14.4 Integration validation

Integration tests SHOULD verify:

- Executable discovery.
- Supported application versions.
- Shell compatibility.
- Initialization behavior.
- Missing executable handling.
- Initialization failure handling.
- Execution-context restrictions.
- Isolation from unrelated configuration.

Tests MUST NOT require every optional application to be installed on every CI runner.

Missing-dependency and incompatible-version scenarios SHOULD be tested explicitly.

14.5 Environment validation

Environment tests SHOULD verify:

- Preservation of existing variables.
- Correct PATH handling.
- Duplicate prevention.
- Platform-specific path behavior.
- Repeated initialization.
- Non-interactive environment requirements.

Tests MUST NOT depend on machine-specific paths or undocumented runner state.

14.6 Deployment validation

Where deployment functionality exists, tests SHOULD verify:

- Idempotent deployment.
- Existing file handling.
- Ownership checks.
- Conflict detection.
- Preservation of unrelated files.
- Permission failures.
- Recovery from incomplete operations.

14.7 Platform validation

Platform-specific behavior MUST be validated in the environments it claims to support.

Validation MUST distinguish between:

- Linux.
- macOS.
- Windows-native environments.
- WSL.
- MSYS2.
- Git Bash.

These environments MUST NOT be treated as interchangeable validation targets.

14.8 Regression validation

Fixes for startup behavior, module loading, environment management, integration failures, and deployment issues SHOULD include regression tests.

Previously fixed failures MUST NOT be reintroduced through unrelated configuration changes.

15. Architectural Constraints

The following constraints are mandatory:

1. The five official shells remain the project's supported scope.
2. Each shell implementation MUST use its native configuration language and runtime.
3. Configuration ownership MUST remain explicit.
4. User-owned configuration MUST NOT be overwritten silently.
5. External application configuration MUST remain outside Shell Config ownership.
6. Optional integrations MUST remain isolated from core configuration.
7. Shell startup MUST NOT install, update, or download software.
8. Non-interactive shells MUST NOT initialize unnecessary interactive functionality.
9. Environment and PATH changes MUST preserve existing user-defined state unless an explicit policy permits modification.
10. Module dependencies and loading conditions MUST be documented.
11. Configuration initialization MUST avoid unnecessary persistent changes.
12. Repeated initialization MUST NOT introduce avoidable duplicate state.
13. Deployment MUST remain separate from runtime initialization.
14. Platform-specific behavior MUST account for actual runtime capabilities.
15. Configuration errors MUST be reported without unnecessarily disrupting unrelated functionality.
16. Validation MUST use native shell runtimes and appropriate platform tooling.
17. Proposed functionality MUST NOT be represented as implemented functionality without supporting evidence.

These constraints apply to all current and future configuration components.

16. Future Configuration Decisions

The following decisions require review before implementation where they materially affect the architecture:

- Final shell-specific configuration directory structure.
- Native startup entry points and loading strategy.
- Module naming and organization.
- Module metadata requirements.
- Core and optional module boundaries.
- Environment variable conventions.
- PATH management strategy.
- Integration enablement and disablement policy.
- Prompt provider selection.
- Configuration deployment and conflict-resolution behavior.
- Diagnostic reporting conventions.
- Cross-platform validation coverage.
- Startup performance targets.
- Automated testing requirements.

A decision that changes configuration ownership, introduces a new dependency, or changes an established initialization contract MUST be documented before implementation.

The project SHOULD prefer the simplest native solution that satisfies the documented requirements.

Future implementation decisions MUST remain consistent with the project's five-shell support policy.

17. Acceptance Criteria

The configuration contract is considered ready for implementation when:

- [ ] The five supported shells have clearly defined configuration boundaries.
- [ ] Native configuration and initialization requirements are documented.
- [ ] Configuration ownership categories are established.
- [ ] User-owned and external tool-owned configuration boundaries are explicit.
- [ ] Supported shell entry points and startup contexts are identified.
- [ ] Interactive and non-interactive behavior is defined.
- [ ] Module responsibilities and dependency requirements are documented.
- [ ] Module loading and failure isolation requirements are established.
- [ ] Environment variable and PATH management requirements are defined.
- [ ] Optional external tool integrations remain isolated.
- [ ] Function, alias, completion, and command override requirements are established.
- [ ] Prompt and interactive behavior is documented.
- [ ] Configuration deployment requirements are separated from runtime initialization.
- [ ] Error handling and diagnostic requirements are defined.
- [ ] Performance and security requirements are documented.
- [ ] Validation requirements cover all five supported shells.
- [ ] Platform-specific validation requirements are established.
- [ ] Related architecture documents are consistent with this contract.

Implementation readiness does not mean that the configuration components have already been implemented, deployed, or validated.

---

<div align="center">HETFS LTD. — Code for a Brighter Future

Same workflow. Same muscle memory. Any OS.

</div>
