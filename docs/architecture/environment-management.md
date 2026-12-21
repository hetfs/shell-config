Environment Management

Project: HETFS Shell Config
Document: Environment Management
Status: Proposed
Version: 1.0
Last Updated: 2026-12-21

1. Purpose

This document defines the architecture and requirements for environment management in HETFS Shell Config.

It establishes consistent principles for managing environment variables, executable search paths, platform detection, and environment propagation across:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

The objective is to provide predictable and portable environment configuration while preserving native shell behavior and existing user settings.

This document defines environment management responsibilities. It does not prescribe a shared implementation language or force all shells to use identical environment-variable mechanisms.

2. Scope

Environment management includes:

- Environment variable initialization.
- PATH construction and modification.
- Platform and runtime detection.
- Variable precedence.
- Environment inheritance.
- Shell-specific environment behavior.
- External tool environment integration.
- Environment validation and diagnostics.
- Safe handling of environment configuration.

It does not include:

- Operating system installation.
- System-wide environment provisioning.
- Package-manager configuration.
- External application installation.
- Secret management infrastructure.
- User dotfiles deployment.
- Terminal emulator configuration.
- Application-specific configuration owned by other repositories.

3. Design Principles

3.1 Native environment mechanisms

Each shell MUST use its native environment-variable and path-management mechanisms.

Shell Config MUST NOT introduce a generic environment abstraction that obscures shell-specific behavior.

3.2 Preserve existing values

Existing user and system environment values MUST be preserved unless an explicit configuration policy authorizes an override.

3.3 Predictable precedence

Environment-variable precedence MUST be documented.

Configuration MUST NOT overwrite values based on accidental module-loading order.

3.4 Idempotent PATH management

Repeated initialization MUST NOT introduce duplicate executable search paths.

Existing entries MUST remain intact unless an explicitly documented policy requires otherwise.

3.5 Minimal environment mutation

Shell Config SHOULD modify only the environment variables necessary for its responsibilities.

It MUST NOT become a general-purpose system environment manager.

3.6 Platform awareness

Environment configuration MUST account for differences between Windows, Linux, macOS, WSL, and other supported execution environments.

3.7 Startup safety

Environment initialization MUST NOT install applications, download dependencies, modify persistent system settings, or require administrative privileges.

4. Environment Ownership

Environment management responsibilities MUST respect the HETFS repository boundaries.

Responsibility| Owner
Shell session environment behavior| Shell Config
Dedicated PowerShell profile management| PowerShell Profile
User-level environment configuration assets| Archdotfiles
System-wide environment provisioning| Arch-Hyprland or the applicable system provisioning owner
Application-specific environment configuration| Explicit application configuration owner
Neovim runtime environment| Neovim Config, within its editor responsibilities
Terminal emulator environment behavior| Outside Shell Config unless an explicit integration is approved

4.1 Shell Config responsibilities

Shell Config MAY:

- Define shell-specific session variables.
- Configure executable search paths.
- Detect shell and platform capabilities.
- Initialize environment values required by shell integrations.
- Provide environment diagnostics.
- Normalize environment behavior where cross-shell consistency is practical.

4.2 External ownership

Shell Config MUST NOT independently manage environment configuration already owned by another repository.

For example, initializing an application in a shell does not transfer ownership of that application's environment configuration to Shell Config.

4.3 PowerShell boundary

PowerShell Profile retains dedicated PowerShell profile management.

Any environment behavior shared between PowerShell Profile and Shell Config MUST follow an explicit integration contract.

The contract MUST identify which repository owns each variable and initialization responsibility.

5. Environment Variables

Environment variables provide configuration and runtime information to processes.

Shell Config MUST distinguish between:

- Shell-local variables.
- Exported or inherited environment variables.
- Read-only runtime variables.
- Application-specific variables.
- Platform-provided variables.

5.1 Shell-local variables

Shell-local variables are available within the current shell according to the target shell's scope rules.

They SHOULD be used for internal configuration state that does not need to be inherited by child processes.

5.2 Exported environment variables

Exported environment variables are inherited by child processes.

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

Availability and meaning vary by operating system and shell.

Shell Config MUST NOT assume that every variable exists on every platform.

5.4 Application-specific variables

Application-specific variables MAY be initialized when required for shell integration.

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
- Preserve the expected casing of platform-specific variables.

6.2 Windows case behavior

Windows environment-variable names are generally case-insensitive.

Unix-like environments generally treat environment-variable names as case-sensitive.

Implementations MUST account for these differences.

For example, "PATH" and "Path" must not be treated as independent values when managing the Windows environment.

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

The architecture MUST distinguish between inherited values, system configuration, user configuration, shell initialization, and temporary command-specific overrides.

7.1 General precedence model

The following model defines the expected behavior:

1. Explicit command or process-level overrides.
2. Existing user-provided environment values.
3. Explicit Shell Config defaults.
4. Platform-provided defaults where no higher-priority value exists.

This is a policy model, not a universal execution order shared by every operating system.

7.2 Existing values

If a variable already exists, Shell Config SHOULD preserve it.

A default SHOULD be assigned only when the variable is absent or empty according to the variable's documented semantics.

An empty value MUST NOT automatically be treated as equivalent to an undefined value when that distinction matters.

7.3 Explicit overrides

A deliberate user override MUST take precedence over a Shell Config default.

Overrides SHOULD be supported through documented configuration mechanisms rather than hidden state.

7.4 Conflicting definitions

If two modules attempt to define the same variable with incompatible values, the conflict MUST be resolved through explicit ownership and precedence rules.

The implementation MUST NOT rely on whichever module happens to load last.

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

8.2 PATH construction

PATH construction SHOULD follow this sequence:

1. Read the inherited PATH.
2. Identify approved directories.
3. Normalize directory representations where supported.
4. Check directory availability when appropriate.
5. Detect existing entries.
6. Add missing entries according to documented precedence.
7. Preserve unrelated entries.
8. Validate the resulting PATH.

This sequence describes the logical process. Implementations MUST use native shell behavior.

8.3 Duplicate prevention

A directory MUST NOT be added repeatedly during the same session.

Duplicate detection MUST account for platform differences.

On Windows, path comparison MUST respect case-insensitive path semantics.

On Unix-like systems, path comparison SHOULD preserve case sensitivity.

The implementation MUST avoid treating different directories as equivalent merely because their names look similar.

8.4 Entry ordering

PATH ordering affects executable selection.

The project MUST document the ordering policy for directories it adds.

It SHOULD avoid changing the selected executable unexpectedly.

A higher-priority directory MUST be introduced only when the intended behavior is clear.

8.5 Missing directories

A missing optional executable directory SHOULD be skipped.

The implementation MUST NOT create missing directories automatically during shell startup.

Missing paths SHOULD be reported through diagnostics when they affect an expected integration.

8.6 Empty PATH entries

Empty PATH entries can have shell- and platform-specific implications.

The implementation MUST NOT silently normalize them without understanding their behavior.

PATH processing MUST preserve or handle empty entries according to the native runtime and documented security policy.

8.7 PATH validation

Tests SHOULD verify:

- Existing entries remain present.
- Approved entries are added.
- Duplicate entries are avoided.
- Entry ordering is deterministic.
- Missing directories are handled safely.
- Repeated initialization is idempotent.
- Platform-specific comparison rules are respected.

9. Platform Detection

Platform detection determines which environment behavior is appropriate for the current runtime.

9.1 Supported platforms

The architecture targets:

- Linux.
- macOS.
- Windows.

Compatibility environments such as WSL and MSYS2 require additional detection and validation.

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

9.6 WSL

WSL is a Linux environment operating within Windows infrastructure.

Shell Config MUST distinguish WSL from native Linux where platform-specific behavior depends on that distinction.

It MUST NOT assume that Windows paths and Linux paths are interchangeable.

9.7 MSYS2 and Git Bash

MSYS2 and Git Bash provide Unix-like shell environments on Windows.

Their path conversion and executable resolution behavior may differ from native Windows and WSL.

They MUST be treated as distinct compatibility environments when testing supports them.

9.8 Capability detection

Capability detection SHOULD be preferred over broad platform assumptions.

For example, the presence of an executable or supported shell feature is often more useful than assuming a specific distribution provides it.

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

11.1 Bash

Bash distinguishes between shell variables and exported environment variables.

Implementations SHOULD use:

- Native variable assignment.
- "export" for child-process environment values.
- Native arrays for safe internal PATH manipulation.
- Appropriate startup files based on execution context.

Bash-specific logic MUST remain valid Bash syntax.

Reference: "GNU Bash Reference Manual" (https://www.gnu.org/software/bash/manual/).

11.2 Zsh

Zsh provides native parameter features for environment management.

Its tied "path" and "PATH" parameters allow array-based PATH management.

Implementations SHOULD use native Zsh behavior rather than reproducing Bash-specific techniques.

Zsh-specific logic MUST remain valid Zsh syntax.

Reference: "Zsh Documentation" (https://zsh.sourceforge.io/Doc/).

11.3 Fish

Fish uses native universal, global, and local variable scopes.

Environment variables can be exported using Fish's native variable options.

Fish provides native path-variable handling.

Implementations SHOULD use Fish's list-based PATH behavior rather than introducing unnecessary string manipulation.

Universal variables MUST NOT be used for transient session state without an explicit requirement.

Reference: "Fish Documentation" (https://fishshell.com/docs/current/).

11.4 PowerShell 7+

PowerShell exposes environment variables through the "Env:" provider.

Environment variables can be accessed through "$env:".

PATH handling MUST account for Windows path semantics and the platform on which PowerShell is running.

PowerShell configuration MUST remain compatible with the dedicated "powershell-profile" integration contract.

Reference: "Microsoft Learn — about_Environment_Variables" (https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables?view=powershell-7.5).

11.5 Nushell

Nushell uses the "$env" record for environment variables.

PATH is represented as a list in Nushell's native environment model.

Implementations SHOULD use native list operations rather than unnecessary delimiter-based string manipulation.

Nushell-specific logic MUST remain valid Nushell syntax.

Reference: "Nushell Documentation — Environment Variables" (https://www.nushell.sh/book/environment.html).

12. Environment Propagation

Environment values may be inherited by child processes.

Shell Config MUST preserve predictable propagation behavior.

12.1 Child processes

Exported environment variables SHOULD be limited to values required by child processes.

Internal shell variables SHOULD remain unexported when possible.

12.2 Subprocess execution

External commands SHOULD receive only the environment inherited through normal shell behavior.

Shell Config MUST NOT introduce unnecessary environment changes before invoking subprocesses.

12.3 Environment isolation

Temporary environment changes SHOULD be scoped to the intended operation.

A command-specific override MUST NOT unintentionally alter the user's persistent shell session.

12.4 Remote execution

Environment propagation over SSH and other remote execution mechanisms is controlled by the remote environment and its configuration.

Shell Config MUST NOT assume that local environment variables are automatically available remotely.

12.5 Automation

Automation environments may provide their own PATH, credentials, temporary directories, and runtime variables.

Shell Config MUST preserve those values unless an explicitly documented integration requires a change.

13. External Tool Integration

External tools may require environment variables or executable paths.

Shell Config MAY provide shell-side initialization for supported integrations.

It MUST distinguish between:

- Tool availability.
- Tool initialization.
- Tool configuration.
- Tool installation.
- Tool updates.

These are separate responsibilities.

13.1 Executable availability

The shell MUST be able to locate an executable before an integration attempts to invoke it.

Missing executables MUST be handled safely.

13.2 Tool-specific variables

Variables such as application-specific configuration paths MUST be defined only when the integration requires them.

Existing user values MUST be preserved.

13.3 No installation behavior

Shell Config MUST NOT install missing tools or attempt package-manager recovery.

Installation belongs to the appropriate system provisioning or application management workflow.

14. Security Requirements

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

14.1 PATH security

PATH ordering can affect which executable runs.

Shell Config MUST avoid introducing untrusted or user-writable directories into privileged execution environments.

It MUST NOT assume that a user-level PATH is appropriate for elevated processes.

14.2 Secrets

Shell Config is not a secret-management system.

Credentials, API tokens, and private keys MUST NOT be embedded in shell configuration files.

Any future secret integration requires a separate security design.

15. Performance Requirements

Environment initialization MUST remain lightweight.

Implementations SHOULD:

- Avoid repeated PATH parsing.
- Avoid unnecessary subprocess execution.
- Avoid package-manager queries.
- Avoid recursive filesystem inspection.
- Avoid network access.
- Cache only state that is safe and valid to reuse.
- Avoid expensive platform detection when native runtime information is already available.

Performance MUST be evaluated separately for each supported shell.

16. Diagnostics and Validation

Shell Config SHOULD provide a controlled way to inspect environment state.

Diagnostics MAY report:

- Detected shell and version.
- Operating system and environment.
- PATH entry count.
- Missing expected directories.
- Duplicate PATH entries.
- Available optional executables.
- Relevant environment-variable presence.
- Platform capability results.

Diagnostics MUST NOT expose secret values.

16.1 Static validation

CI MUST validate shell syntax using native tools.

Shell| Validation
Bash| "bash -n"
Zsh| "zsh -n"
Fish| "fish --no-execute"
PowerShell| PowerShell parser validation
Nushell| Native parser validation

16.2 Behavioral validation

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

16.3 Platform validation

The project SHOULD validate environment behavior on representative Linux, macOS, and Windows environments.

WSL and MSYS2 compatibility MUST be tested separately if included in the supported platform matrix.

17. Architectural Constraints

The following requirements are mandatory:

1. Each shell MUST use native environment-management mechanisms.
2. Existing user and system environment values MUST be preserved unless explicitly overridden.
3. PATH changes MUST be deterministic and idempotent.
4. PATH ordering MUST be documented.
5. Platform detection MUST distinguish relevant execution environments.
6. Shell Config MUST NOT manage system-wide environment provisioning.
7. Shell Config MUST NOT install or update external applications.
8. Application-specific configuration ownership MUST remain explicit.
9. Environment propagation MUST remain predictable.
10. Secrets MUST NOT be embedded in configuration files.
11. Diagnostics MUST NOT expose sensitive values.
12. Startup environment initialization MUST remain lightweight.
13. PowerShell integration MUST respect PowerShell Profile ownership.
14. User-level configuration deployment MUST remain within Archdotfiles.
15. System provisioning MUST remain within Arch-Hyprland.

18. Decisions Required Before Implementation

The following decisions remain open:

- Final list of Shell Config-managed environment variables.
- HETFS-specific variable naming convention, if needed.
- PATH entry ordering policy.
- Policy for missing executable directories.
- Platform capability detection implementation.
- XDG integration requirements.
- Environment diagnostics interface.
- PowerShell integration contract.
- Environment compatibility test matrix.
- Minimum supported shell versions.

These decisions MUST be documented before they become implementation requirements.

19. Acceptance Criteria

This document is ready for implementation when:

- Environment ownership is explicit.
- Native environment mechanisms are defined for all five shells.
- Variable precedence is documented.
- Existing user values are preserved.
- PATH management is deterministic and idempotent.
- Platform detection requirements are defined.
- XDG behavior is documented.
- Environment propagation is predictable.
- External tool integrations remain optional.
- Security and performance requirements are enforceable.
- Environment validation covers supported shells and platforms.
- Cross-repository ownership boundaries are respected.
- Remaining implementation decisions are resolved or tracked.

20. References

- "GNU Bash Reference Manual" (https://www.gnu.org/software/bash/manual/)
- "Zsh Documentation" (https://zsh.sourceforge.io/Doc/)
- "Fish Documentation" (https://fishshell.com/docs/current/)
- "Microsoft Learn — about_Environment_Variables" (https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_environment_variables?view=powershell-7.5)
- "Nushell Documentation — Environment Variables" (https://www.nushell.sh/book/environment.html)
- "XDG Base Directory Specification" (https://specifications.freedesktop.org/basedir-spec/latest/)

---

HETFS LTD. — Code for a Brighter Future
