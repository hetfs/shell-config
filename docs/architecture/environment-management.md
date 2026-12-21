Environment Management

Project: HETFS Shell Config
Document: Environment Management
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

---

1. Purpose

This document defines the architecture and requirements for environment management in HETFS Shell Config.

It establishes consistent principles for managing environment variables, executable search paths, platform detection, and environment propagation across the five officially supported shells:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

The objective is to provide predictable and portable environment configuration while preserving native shell behavior, existing user settings, and the startup requirements of each shell.

This document defines environment management responsibilities. It does not prescribe a shared implementation language or require all shells to use identical environment-variable mechanisms.

Environment initialization MUST align with the startup lifecycle defined in the "Startup Lifecycle" (./startup-lifecycle.md) document and the compatibility requirements defined in "Shell and Platform Support" (./shell-support.md).

2. Scope

Environment management includes:

- Environment variable initialization.
- PATH construction and modification.
- Platform and runtime detection.
- Variable precedence.
- Environment inheritance and propagation.
- Shell-specific environment behavior.
- Optional external tool environment integration.
- Environment validation and diagnostics.
- Safe handling of environment configuration.
- Startup-context-aware environment initialization.

It does not include:

- Operating system installation.
- System-wide environment provisioning.
- Package-manager configuration.
- External application installation or updates.
- Secret management infrastructure.
- User dotfiles deployment.
- Terminal emulator configuration.
- Application-specific configuration beyond optional shell-side integration.

3. Design Principles

3.1 Native environment mechanisms

Each shell MUST use its native environment-variable and path-management mechanisms.

Shell Config MUST NOT introduce a generic environment abstraction that obscures shell-specific behavior.

Implementations MAY share architectural requirements, but their internal environment handling MUST remain compatible with each shell's native runtime.

3.2 Preserve existing values

Existing user and system environment values MUST be preserved unless an explicit configuration policy authorizes an override.

Shell Config MUST NOT replace inherited environment values simply to enforce a preferred configuration.

3.3 Predictable precedence

Environment-variable precedence MUST be documented.

Configuration MUST NOT overwrite values based on accidental module-loading order or startup-file execution order.

3.4 Idempotent PATH management

Repeated initialization MUST NOT introduce duplicate executable search paths.

Existing entries MUST remain intact unless an explicitly documented policy requires otherwise.

3.5 Minimal environment mutation

Shell Config SHOULD modify only the environment variables necessary for its responsibilities.

It MUST NOT become a general-purpose system environment manager.

3.6 Platform awareness

Environment configuration MUST account for differences between Linux, macOS, and Windows.

Compatibility environments such as WSL, MSYS2, and Git Bash MUST be distinguished from native operating-system environments when their behavior differs.

3.7 Startup-context awareness

Environment initialization MUST respect the shell's startup context.

Implementations MUST distinguish between login, interactive, and non-interactive execution where those distinctions apply.

Environment initialization MUST NOT assume that every shell invocation represents an interactive user session.

3.8 Startup safety

Environment initialization MUST NOT:

- Install applications or dependencies.
- Download dependencies.
- Modify persistent system settings.
- Require administrative privileges.
- Create directories automatically.
- Perform network operations.
- Execute unnecessary external processes.

3.9 Graceful degradation

Optional environment integrations MUST fail safely when their dependencies or expected capabilities are unavailable.

A missing optional executable or directory MUST NOT prevent the shell from starting normally.

4. Environment Management Boundaries

Environment management is limited to the current shell session and the environment inherited by its child processes.

Shell Config MAY configure shell-specific variables, exported environment values, and executable search paths required by its documented responsibilities.

It MUST NOT assume ownership of system-wide, application-specific, or user-level configuration outside this scope.

4.1 Shell Config responsibilities

Shell Config MAY:

- Define shell-specific session variables.
- Configure executable search paths.
- Detect shell and platform capabilities.
- Initialize environment values required by optional shell integrations.
- Provide environment diagnostics.
- Normalize environment behavior where cross-shell consistency is practical.
- Preserve environment values inherited from the parent process.

4.2 External configuration boundaries

Shell Config MUST NOT independently manage environment configuration that belongs to an external application, operating system, or provisioning workflow.

Initializing an application integration in a shell does not transfer ownership of that application's configuration or installation to Shell Config.

4.3 PowerShell compatibility

PowerShell environment management MUST use native PowerShell 7+ mechanisms.

The implementation MUST remain compatible with the supported PowerShell versions and operating systems defined in "Shell and Platform Support" (./shell-support.md).

Where PowerShell profile integration is required, the relevant behavior MUST remain compatible with "HETFS pwsh-config" (https://github.com/hetfs/pwsh-config).

This reference does not establish a cross-repository ownership contract. Shell Config remains responsible only for its own shell-side environment behavior.

5. Environment Variables

Environment variables provide configuration and runtime information to processes.

Shell Config MUST distinguish between:

- Shell-local variables.
- Exported or inherited environment variables.
- Runtime-controlled variables.
- Application-specific variables.
- Platform-provided variables.

5.1 Shell-local variables

Shell-local variables are available within the current shell according to the target shell's scope rules.

They SHOULD be used for internal configuration state that does not need to be inherited by child processes.

5.2 Exported environment variables

Exported environment variables are inherited by child processes according to the operating system and shell runtime.

They SHOULD be used when an external application or subprocess requires the value.

Shell Config MUST avoid exporting variables unnecessarily.

5.3 Runtime variables

Runtime-provided variables MUST be treated as external state.

Examples include:

- "HOME"
- "USER"
- "SHELL"
- "PATH"
- "PWD"
- "TMPDIR"
- "TEMP"
- "TMP"
- "XDG_CONFIG_HOME"
- "XDG_DATA_HOME"
- "XDG_CACHE_HOME"

Availability, casing, and meaning vary by operating system and shell.

Shell Config MUST NOT assume that every variable exists on every platform.

It MUST account for shell-specific representations of environment values. For example, Nushell represents environment values through its native environment model, while PowerShell exposes them through the "Env:" provider.

5.4 Application-specific variables

Application-specific variables MAY be initialized when required for an optional shell integration.

They MUST follow the application's documented interface.

Shell Config MUST NOT redefine application-specific behavior without an explicit architectural reason.

6. Variable Naming and Conventions

Environment-variable names MUST be descriptive and consistent.

The implementation SHOULD preserve established conventions used by the operating system and external applications.

6.1 Naming rules

- Use established environment-variable names where available.
- Do not create competing aliases for standard variables.
- Avoid unnecessary project-specific prefixes.
- Use a consistent prefix for genuinely HETFS-specific variables if required.
- Document variables with non-obvious behavior.
- Preserve expected platform-specific casing.

6.2 Windows case behavior

Windows environment-variable names are generally case-insensitive.

Unix-like environments generally treat environment-variable names as case-sensitive.

Implementations MUST account for these differences.

For example, "PATH" and "Path" MUST NOT be treated as independent environment variables when managing the Windows environment.

6.3 Reserved variables

Shell Config MUST NOT casually redefine runtime-controlled variables.

Examples include:

- "HOME"
- "PWD"
- "OLDPWD"
- "SHELL"
- "USER"
- "PATH"

Changes to these variables require an explicit technical justification and validation.

7. Variable Precedence

Environment values may originate from multiple sources.

The architecture MUST distinguish between inherited values, platform-provided configuration, user configuration, Shell Config defaults, and temporary command-specific overrides.

7.1 General precedence model

The following model defines the expected policy:

1. Explicit command- or process-level overrides.
2. Existing user-provided environment values.
3. Explicit Shell Config defaults.
4. Platform-provided defaults when no higher-priority value exists.

This is a policy model, not a universal execution order shared by every operating system.

Implementations MUST respect the native environment inheritance and startup behavior of the target shell.

7.2 Existing values

If a variable already exists, Shell Config SHOULD preserve it.

A default SHOULD be assigned only when the variable is absent or empty according to the variable's documented semantics.

An empty value MUST NOT automatically be treated as equivalent to an undefined value when that distinction matters.

7.3 Explicit overrides

A deliberate user override MUST take precedence over a Shell Config default.

Overrides SHOULD be supported through documented configuration mechanisms rather than hidden state.

7.4 Conflicting definitions

If two modules attempt to define the same variable with incompatible values, the conflict MUST be resolved through explicit precedence rules.

The implementation MUST NOT rely on whichever module happens to load last.

7.5 Startup ordering

Environment initialization MUST occur before any optional integration that depends on the affected variables.

Modules MUST NOT redefine environment values established by earlier startup stages unless an explicit override policy permits it.

The startup lifecycle MUST define the order in which environment initialization and dependent integrations execute.

8. PATH Management

PATH is a critical part of the shell environment.

It determines how the shell and child processes locate executables.

PATH management MUST be safe, deterministic, and idempotent.

8.1 PATH responsibilities

Shell Config MAY add approved user-level executable directories to the current shell environment.

It MUST NOT:

- Install executables.
- Modify package-manager state.
- Change system-wide PATH configuration.
- Remove unrelated entries.
- Replace the complete PATH without an explicit policy.
- Assume a fixed installation location across platforms.
- Create missing directories during startup.

8.2 PATH construction

PATH construction SHOULD follow this logical sequence:

1. Read the inherited PATH using the shell's native environment representation.
2. Identify approved directories.
3. Normalize directory representations where supported.
4. Check directory availability when appropriate.
5. Detect existing entries.
6. Add missing entries according to the documented ordering policy.
7. Preserve unrelated entries.
8. Validate the resulting PATH.

Implementations MUST use native shell behavior rather than imposing a shared string-processing implementation.

8.3 Duplicate prevention

A directory MUST NOT be added repeatedly during the same session.

Duplicate detection MUST account for platform differences.

- Windows path comparison MUST respect case-insensitive path semantics.
- Unix-like path comparison SHOULD preserve case sensitivity.
- Path comparison MUST account for relevant native path representation rules.

The implementation MUST NOT treat different directories as equivalent merely because their names look similar.

8.4 Entry ordering

PATH ordering affects executable selection.

The project MUST document the ordering policy for directories it adds.

It SHOULD avoid changing the selected executable unexpectedly.

A higher-priority directory MUST be introduced only when the intended behavior is clear.

The implementation MUST preserve inherited ordering unless an explicit policy requires a change.

8.5 Missing directories

A missing optional executable directory SHOULD be skipped.

The implementation MUST NOT create missing directories automatically during shell startup.

Missing paths SHOULD be reported through diagnostics when they affect an expected integration.

8.6 Empty PATH entries

Empty PATH entries can have shell- and platform-specific implications.

The implementation MUST NOT silently normalize them without understanding their native behavior.

PATH processing MUST preserve or handle empty entries according to the native runtime and documented security policy.

8.7 Native PATH representations

Shell Config MUST use each shell's native PATH representation.

Shell| Native PATH behavior
Bash| Colon-delimited environment value; arrays MAY be used for safe internal manipulation.
Zsh| Native "path" array tied to "PATH".
Fish| List-based path variable with native export behavior.
PowerShell 7+| Environment PATH exposed as a platform-dependent string; path entries are separated using native platform conventions.
Nushell| List-based PATH representation in the native environment model.

Implementations MUST avoid unnecessary delimiter-based manipulation when a shell provides a native list or array representation.

8.8 PATH validation

Tests SHOULD verify:

- Existing entries remain present.
- Approved entries are added.
- Duplicate entries are avoided.
- Entry ordering is deterministic.
- Missing directories are handled safely.
- Repeated initialization is idempotent.
- Platform-specific comparison rules are respected.
- Native PATH representations are preserved.

9. Platform and Runtime Detection

Platform detection determines which environment behavior is appropriate for the current runtime.

9.1 Compatibility targets

The project targets Linux, macOS, and Windows across the five officially supported shells.

The compatibility policy distinguishes intended targets from validated support.

An intended platform target MUST NOT be described as verified compatibility until the required validation evidence exists.

The current compatibility classification and validation requirements are defined in "Shell and Platform Support" (./shell-support.md).

9.2 Detection requirements

Platform detection MUST use reliable native runtime information.

It MUST distinguish between:

- Operating system.
- Shell implementation.
- Shell version.
- Process architecture.
- Execution environment.
- Relevant platform capabilities.

The implementation MUST NOT infer the operating system solely from the current shell name.

9.3 Linux

Linux-specific behavior MAY account for:

- Distribution differences.
- User home directories.
- XDG Base Directory conventions.
- Filesystem layout.
- Executable directory conventions.

Shell Config MUST NOT assume that every Linux environment uses the same distribution or package manager.

9.4 macOS

macOS-specific behavior MAY account for:

- User configuration directories.
- System-provided executables.
- Architecture differences.
- Common application installation locations.
- Login-session environment behavior.

Shell Config MUST NOT assume that every macOS installation uses the same package manager.

9.5 Windows

Windows-specific behavior MUST account for:

- Native Windows paths.
- Environment-variable case behavior.
- PowerShell 7+.
- Windows executable extensions.
- Native process environment inheritance.
- User-level and system-level environment differences.

Windows-native shell execution MUST be distinguished from compatibility environments such as WSL, MSYS2, and Git Bash.

9.6 WSL

WSL is a Linux environment operating within Windows infrastructure.

Shell Config MUST distinguish WSL from native Linux when platform-specific behavior depends on that distinction.

It MUST NOT assume that Windows paths and Linux paths are interchangeable.

WSL compatibility MUST be validated separately from native Linux and Windows environments.

9.7 MSYS2 and Git Bash

MSYS2 and Git Bash provide Unix-like shell environments on Windows.

Their path conversion and executable resolution behavior may differ from native Windows and WSL.

They MUST be treated as distinct compatibility environments during validation.

Support for these environments MUST be explicitly classified in the compatibility policy. Their presence MUST NOT be interpreted as automatic support for every shell or platform combination.

9.8 Capability detection

Capability detection SHOULD be preferred over broad platform assumptions.

For example, the presence of an executable or supported shell feature is often more useful than assuming a specific distribution provides it.

Capability checks MUST remain lightweight and MUST NOT invoke installation or package-manager operations.

10. XDG Base Directory Support

On supported Unix-like environments, Shell Config SHOULD respect the XDG Base Directory specification.

Relevant variables include:

Variable| Purpose
"XDG_CONFIG_HOME"| User configuration files
"XDG_DATA_HOME"| User data files
"XDG_STATE_HOME"| User state files
"XDG_CACHE_HOME"| User cache files
"XDG_RUNTIME_DIR"| User runtime files

10.1 Default behavior

When an XDG variable is unset, applications may use the specification's default locations.

Shell Config MUST NOT redefine XDG defaults without a documented requirement.

10.2 Existing configuration

Existing XDG values MUST be preserved.

The project MUST NOT assume that all users store configuration under "~/.config".

10.3 Scope

XDG support MUST remain within environment configuration responsibilities.

Shell Config MUST NOT become a general-purpose manager for application configuration files.

Reference: "XDG Base Directory Specification" (https://specifications.freedesktop.org/basedir-spec/latest/).

11. Shell-Specific Environment Behavior

Each shell MUST implement environment behavior using native mechanisms.

Shell-specific implementations MUST also respect the startup contexts and startup-file behavior defined in "Startup Lifecycle" (./startup-lifecycle.md).

11.1 Bash

Bash distinguishes between shell variables and exported environment variables.

Implementations SHOULD use:

- Native variable assignment.
- "export" for child-process environment values.
- Native arrays for safe internal PATH manipulation.
- Appropriate startup files based on login and interactive execution context.

Bash-specific logic MUST remain valid Bash syntax.

Environment initialization MUST NOT assume that ".bashrc" is loaded in every Bash execution context.

Reference: "GNU Bash Reference Manual" (https://www.gnu.org/software/bash/manual/).

11.2 Zsh

Zsh provides native parameter features for environment management.

Its tied "path" and "PATH" parameters allow array-based PATH management.

Implementations SHOULD use native Zsh behavior rather than reproducing Bash-specific techniques.

Zsh-specific logic MUST remain valid Zsh syntax.

Environment initialization MUST respect the distinction between login, interactive, and non-interactive Zsh sessions.

Reference: "Zsh Documentation" (https://zsh.sourceforge.io/Doc/).

11.3 Fish

Fish uses native universal, global, and local variable scopes.

Environment variables can be exported using Fish's native variable options.

Fish provides native list-based PATH handling.

Implementations SHOULD use native list operations rather than introducing unnecessary string manipulation.

Universal variables MUST NOT be used for transient session state without an explicit requirement.

Environment initialization MUST respect Fish's native startup behavior and MUST NOT assume that interactive configuration is loaded for every invocation.

Reference: "Fish Documentation" (https://fishshell.com/docs/current/).

11.4 PowerShell 7+

PowerShell exposes environment variables through the "Env:" provider.

Environment variables can be accessed through "$env:".

PATH handling MUST account for Windows path semantics and the platform on which PowerShell is running.

Implementations MUST support PowerShell 7+ and MUST NOT introduce Windows PowerShell 5.1 compatibility requirements.

Environment initialization MUST respect PowerShell's distinction between profile scopes and execution contexts. It MUST NOT assume that an interactive profile is loaded for non-interactive execution.

PowerShell-specific logic MUST remain valid PowerShell syntax.

Reference: "Microsoft Learn — about_Environment_Variables" (https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables?view=powershell-7.5).

11.5 Nushell

Nushell uses the "$env" record for environment variables.

PATH is represented as a list in Nushell's native environment model.

Implementations SHOULD use native list operations rather than unnecessary delimiter-based string manipulation.

Nushell-specific logic MUST remain valid Nushell syntax.

Environment initialization MUST respect Nushell's native configuration and environment startup behavior.

Reference: "Nushell Documentation — Environment Variables" (https://www.nushell.sh/book/environment.html).

12. Startup Lifecycle Integration

Environment initialization is part of the shell startup lifecycle.

It MUST follow the startup stages and execution-context requirements defined in "Startup Lifecycle" (./startup-lifecycle.md).

12.1 Initialization ordering

Where the shell's startup model supports distinct initialization stages, environment management SHOULD execute before dependent integrations.

The logical order is:

1. Detect the shell and runtime context.
2. Identify the operating system and execution environment.
3. Initialize approved environment variables.
4. Construct and validate PATH.
5. Evaluate required platform capabilities.
6. Initialize optional integrations that depend on the environment.
7. Continue with remaining interactive shell configuration.

This sequence defines architectural dependencies. It does not prescribe identical startup-file ordering across shells.

12.2 Login sessions

Login sessions MAY receive environment values from the operating system, login manager, parent process, or shell-specific login configuration.

Shell Config MUST preserve inherited values and MUST avoid duplicating initialization when login and interactive startup stages both execute.

12.3 Interactive sessions

Interactive sessions MAY initialize environment values and optional integrations required by the user's command-line workflow.

Repeated interactive initialization MUST remain idempotent.

12.4 Non-interactive sessions

Non-interactive sessions MUST NOT depend on interactive-only configuration.

Environment initialization required for scripts or child processes MUST be separated from interactive presentation and convenience features.

Shell Config MUST NOT introduce prompts, terminal-dependent behavior, or interactive-only commands into non-interactive execution.

12.5 Repeated startup execution

A shell may load different startup files depending on its invocation mode.

Environment initialization MUST account for this behavior.

The implementation MUST NOT assume that each environment setup function runs exactly once unless the startup lifecycle guarantees that condition.

12.6 Startup failure handling

An unavailable optional directory, executable, or capability MUST NOT prevent the shell from starting.

Environment initialization SHOULD report actionable diagnostics when an expected requirement is missing.

Errors MUST NOT expose secret values or unnecessarily interrupt non-interactive execution.

13. Environment Propagation

Environment values may be inherited by child processes.

Shell Config MUST preserve predictable propagation behavior.

13.1 Child processes

Exported environment variables SHOULD be limited to values required by child processes.

Internal shell variables SHOULD remain unexported when possible.

13.2 Subprocess execution

External commands SHOULD receive the environment inherited through normal shell behavior.

Shell Config MUST NOT introduce unnecessary environment changes before invoking subprocesses.

13.3 Environment isolation

Temporary environment changes SHOULD be scoped to the intended operation.

A command-specific override MUST NOT unintentionally alter the user's persistent shell session.

13.4 Remote execution

Environment propagation over SSH and other remote execution mechanisms is controlled by the remote environment and its configuration.

Shell Config MUST NOT assume that local environment variables are automatically available remotely.

13.5 Automation

Automation environments may provide their own PATH, credentials, temporary directories, and runtime variables.

Shell Config MUST preserve those values unless an explicitly documented integration requires a change.

Environment initialization MUST remain safe in automation and other non-interactive execution contexts.

14. External Tool Integration

External tools may require environment variables or executable paths.

Shell Config MAY provide shell-side initialization for optional integrations.

It MUST distinguish between:

- Tool availability.
- Tool initialization.
- Tool configuration.
- Tool installation.
- Tool updates.

These are separate responsibilities.

14.1 Executable availability

The shell MUST be able to locate an executable before an integration attempts to invoke it.

Missing executables MUST be handled safely.

14.2 Tool-specific variables

Variables such as application-specific configuration paths MUST be defined only when the integration requires them.

Existing user values MUST be preserved.

14.3 No installation behavior

Shell Config MUST NOT install missing tools or attempt package-manager recovery.

It MUST NOT download dependencies or modify application installations during startup.

15. Security Requirements

Environment management MUST follow secure configuration practices.

The implementation MUST:

- Avoid storing secrets in source-controlled configuration.
- Avoid printing sensitive values in diagnostics.
- Avoid exporting internal variables unnecessarily.
- Avoid trusting unvalidated external path values.
- Avoid unsafe path construction.
- Avoid changing system-wide environment configuration.
- Avoid privilege escalation.
- Preserve inherited security-related variables unless an explicit policy authorizes a change.

15.1 PATH security

PATH ordering can affect which executable runs.

Shell Config MUST avoid introducing untrusted or user-writable directories into privileged execution environments.

It MUST NOT assume that a user-level PATH is appropriate for elevated processes.

15.2 Secrets

Shell Config is not a secret-management system.

Credentials, API tokens, and private keys MUST NOT be embedded in shell configuration files.

Any future secret integration requires a separate security design.

16. Performance Requirements

Environment initialization MUST remain lightweight.

Implementations SHOULD:

- Avoid repeated PATH parsing.
- Avoid unnecessary subprocess execution.
- Avoid package-manager queries.
- Avoid recursive filesystem inspection.
- Avoid network access.
- Cache only state that is safe and valid to reuse.
- Avoid expensive platform detection when native runtime information is already available.
- Avoid repeating work across startup stages when safe deduplication is possible.

Performance MUST be evaluated separately for each supported shell and relevant execution context.

17. Diagnostics and Validation

Shell Config SHOULD provide a controlled way to inspect environment state.

Diagnostics MAY report:

- Detected shell and version.
- Operating system and execution environment.
- Process architecture.
- PATH entry count.
- Missing expected directories.
- Duplicate PATH entries.
- Available optional executables.
- Relevant environment-variable presence.
- Platform capability results.
- Startup context where detectable.

Diagnostics MUST NOT expose secret values.

17.1 Static validation

CI MUST validate shell syntax using native tools.

Shell| Validation
Bash| "bash -n"
Zsh| "zsh -n"
Fish| "fish --no-execute"
PowerShell 7+| PowerShell parser validation
Nushell| Native parser validation

Validation commands MUST be checked against the declared minimum supported shell versions.

17.2 Behavioral validation

Tests SHOULD verify:

- Variable precedence.
- Existing-value preservation.
- Correct export behavior.
- PATH construction.
- Duplicate prevention.
- Path ordering.
- Missing-directory handling.
- Platform detection.
- Environment propagation.
- Repeated initialization.
- Non-interactive behavior.
- Startup-context-specific behavior.
- Graceful handling of missing optional integrations.

17.3 Platform validation

Environment behavior SHOULD be validated on representative Linux, macOS, and Windows environments.

The validation process MUST distinguish Windows-native execution from WSL, MSYS2, and Git Bash.

WSL and MSYS2 compatibility MUST be tested separately if included in the supported compatibility matrix.

Git Bash MUST NOT be treated as interchangeable with native Windows or WSL.

17.4 Compatibility evidence

A platform or shell combination MUST NOT be classified as verified solely because its configuration parses successfully.

Validation evidence SHOULD identify:

- Operating system and version.
- Shell and version.
- Execution environment.
- Startup context.
- Tests performed.
- Known limitations.
- Validation date.

The support classification MUST follow "Shell and Platform Support" (./shell-support.md).

18. Architectural Constraints

The following requirements are mandatory:

1. Each shell MUST use native environment-management mechanisms.
2. Existing user and system environment values MUST be preserved unless explicitly overridden.
3. PATH changes MUST be deterministic and idempotent.
4. PATH ordering MUST be documented.
5. Platform detection MUST distinguish relevant execution environments.
6. Shell Config MUST NOT manage system-wide environment provisioning.
7. Shell Config MUST NOT install or update external applications.
8. Application-specific environment integration MUST remain optional and documented.
9. Environment propagation MUST remain predictable.
10. Secrets MUST NOT be embedded in configuration files.
11. Diagnostics MUST NOT expose sensitive values.
12. Startup environment initialization MUST remain lightweight.
13. Environment initialization MUST respect the startup lifecycle.
14. Non-interactive execution MUST NOT depend on interactive-only configuration.
15. Compatibility claims MUST be supported by validation evidence.
16. PowerShell support MUST target PowerShell 7+.
17. Windows-native, WSL, and MSYS2 execution MUST be distinguished during validation.
18. Shell-specific PATH representations MUST use native mechanisms.

19. Decisions Required Before Implementation

The following decisions remain open:

- Final list of Shell Config-managed environment variables.
- HETFS-specific variable naming convention, if needed.
- PATH entry ordering policy.
- Policy for missing executable directories.
- Platform and capability detection implementation.
- XDG integration requirements.
- Environment diagnostics interface.
- Startup-context-specific initialization requirements.
- Environment compatibility test matrix.
- Minimum supported shell versions.
- Exact validation commands for the declared minimum versions.

These decisions MUST be documented before they become implementation requirements.

20. Acceptance Criteria

This document is ready for implementation when:

- Environment management responsibilities are explicit.
- Native environment mechanisms are defined for all five shells.
- Variable precedence is documented.
- Existing user values are preserved.
- PATH management is deterministic and idempotent.
- PATH ordering and missing-directory behavior are defined.
- Platform detection requirements are defined.
- Windows-native, WSL, and MSYS2 environments are distinguished.
- XDG behavior is documented.
- Environment propagation is predictable.
- Startup-context requirements align with the startup lifecycle.
- Non-interactive execution does not depend on interactive-only configuration.
- External tool integrations remain optional.
- Security and performance requirements are enforceable.
- Environment validation covers the declared shell and platform compatibility targets.
- Remaining implementation decisions are resolved or tracked.

21. References

- "GNU Bash Reference Manual" (https://www.gnu.org/software/bash/manual/)
- "Zsh Documentation" (https://zsh.sourceforge.io/Doc/)
- "Fish Documentation" (https://fishshell.com/docs/current/)
- "Microsoft Learn — about_Environment_Variables" (https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables?view=powershell-7.5)
- "Nushell Documentation — Environment Variables" (https://www.nushell.sh/book/environment.html)
- "XDG Base Directory Specification" (https://specifications.freedesktop.org/basedir-spec/latest/)

---

HETFS LTD. — Code for a Brighter Future
