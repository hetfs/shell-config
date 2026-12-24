Startup Lifecycle

Predictable initialization. Native startup behavior. Safe execution.

Field| Value
Project| HETFS Shell Config
Status| Proposed
Version| 1.3
Last updated| 2026-12-24

---

Table of Contents

1. "Purpose" (#1-purpose)
2. "Startup Design Principles" (#2-startup-design-principles)
3. "Execution Contexts" (#3-execution-contexts)
4. "Logical Startup Lifecycle" (#4-logical-startup-lifecycle)
5. "Bash Startup Lifecycle" (#5-bash-startup-lifecycle)
6. "Zsh Startup Lifecycle" (#6-zsh-startup-lifecycle)
7. "Fish Startup Lifecycle" (#7-fish-startup-lifecycle)
8. "PowerShell 7+ Startup Lifecycle" (#8-powershell-7-startup-lifecycle)
9. "Nushell Startup Lifecycle" (#9-nushell-startup-lifecycle)
10. "Environment and PATH Initialization" (#10-environment-and-path-initialization)
11. "Interactive Initialization" (#11-interactive-initialization)
12. "Optional Integration Initialization" (#12-optional-integration-initialization)
13. "Startup Safety" (#13-startup-safety)
14. "Startup Performance" (#14-startup-performance)
15. "Error Handling and Diagnostics" (#15-error-handling-and-diagnostics)
16. "Validation Requirements" (#16-validation-requirements)
17. "Architectural Constraints" (#17-architectural-constraints)
18. "Outstanding Decisions" (#18-outstanding-decisions)
19. "Acceptance Criteria" (#19-acceptance-criteria)
20. "References" (#20-references)

---

1. Purpose

This document defines startup and initialization requirements for HETFS Shell Config across "Bash" (https://www.gnu.org/software/bash/), "Zsh" (https://www.zsh.org/), "Fish" (https://fishshell.com/), "PowerShell 7+" (https://github.com/PowerShell/PowerShell), and "Nushell" (https://www.nushell.sh/).

It defines startup files, execution contexts, initialization order, environment boundaries, interactive behavior, optional integrations, safety, performance, error handling, and validation.

The goal is predictable startup that respects native shell behavior, automation, and user-owned configuration.

This document defines architectural requirements. It does not imply that every shell implementation or integration is complete.

2. Startup Design Principles

Principle| Requirement
Native| Respect each shell's startup files, execution model, environment, and host behavior.
Separated| Keep environment initialization separate from interactive configuration.
User-controlled| Preserve user-owned configuration and require explicit authorization for persistent changes.
Lightweight| Minimize processes, filesystem scans, repeated discovery, and unnecessary initialization.
Independent| No shell depends on another shell's runtime, syntax, or configuration.
Deployment-free| Startup loads configuration already deployed. It does not install, provision, or deploy configuration.
Failure-isolated| An optional integration failure does not prevent unrelated configuration from loading.
Evidence-based| Documented behavior and compatibility claims require validation.

User configuration and ownership follow the "Configuration Contract" (./configuration-contract.md).

3. Execution Contexts

Context| Meaning| Typical responsibilities
Login| A shell participating in a login session or explicitly started as a login shell.| Session environment and login-specific behavior.
Interactive| A shell accepting direct user input.| Prompt, completion, bindings, aliases, and integrations.
Non-interactive| Scripts, CI, command substitution, subprocesses, and remote commands.| Only initialization required by the executing commands.

Login and interactive are independent properties. A shell can be login and interactive, login and non-interactive, non-login and interactive, or non-login and non-interactive.

Each implementation MUST detect these contexts using native mechanisms. It MUST NOT infer one property from another.

Non-interactive startup MUST NOT emit unexpected output that can break scripts, pipelines, automation, or machine-readable output.

3.1 Remote execution

SSH commands, PowerShell remoting, and automation runners can load different startup files.

Implementations MUST NOT assume:

- A local terminal is available.
- Interactive configuration has loaded.
- Local user configuration is present.
- Input is available.
- Environment variables have been inherited unchanged.

Remote execution MUST NOT require user input or interactive-only capabilities.

4. Logical Startup Lifecycle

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

This is a logical dependency model, not a shared loader or identical file structure.

Each shell implementation MUST document its actual startup files, initialization order, dependencies, and context boundaries.

Required initialization failures MUST be reported. Optional failures MUST NOT block unrelated configuration. The shell SHOULD remain usable wherever safe.

5. Bash Startup Lifecycle

Bash 4.4 or newer is the minimum project requirement.

5.1 Native startup files

File| Execution context
"/etc/profile"| Login shell
"~/.bash_profile"| Login shell, when present
"~/.bash_login"| Login shell, if no earlier login file exists
"~/.profile"| Login shell, if neither earlier login file exists
"~/.bashrc"| Interactive non-login shell
File named by "BASH_ENV"| Non-interactive shell, when configured
"~/.bash_logout"| Login shell exit

Bash reads only the first available user login file in the listed order.

Some distributions also load a system-wide Bash configuration file. A login file may source "~/.bashrc", but Shell Config MUST NOT assume this happens.

5.2 Special cases

- A non-interactive Bash shell started by a remote daemon may read "~/.bashrc".
- POSIX mode and invocation as "sh" change startup behavior.
- "--login", "--noprofile", and "--norc" alter startup processing.
- "BASH_ENV" can introduce initialization into non-interactive processes.

Configuration MUST account for these behaviors and avoid unintended interactive initialization.

5.3 Responsibilities

Context| Shell Config responsibility
Login| Approved login environment initialization.
Interactive| Modules, aliases, functions, completion, prompt, and integrations.
Non-interactive| Only explicitly required lightweight behavior.
Logout| No additional behavior by default.

The Bash implementation MUST preserve native startup semantics and existing user configuration.

5.4 Configuration precedence

Bash uses native module loading and an optional local configuration stage.

The "HETFS_CONFIG_PRECEDENCE" setting controls conflicts between existing user definitions and HETFS definitions:

Value| Behavior
"user"| Preserve existing user aliases and functions.
"hetfs"| Give HETFS definitions precedence.
Unset| Use "user".
Invalid| Fall back to "user" and issue a diagnostic.

The local configuration stage loads after HETFS modules, allowing local definitions to override them where supported.

This mechanism MUST remain native to Bash. It MUST NOT become a shared alias registry or cross-shell synchronization mechanism.

Reference: "Bash Startup Files" (https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html).

6. Zsh Startup Lifecycle

6.1 Native startup order

Order| File| Execution context| Responsibility
1| "/etc/zshenv", ".zshenv"| Normally every invocation| Minimal environment initialization.
2| "/etc/zprofile", ".zprofile"| Login shell| Login-specific environment behavior.
3| "/etc/zshrc", ".zshrc"| Interactive shell| Interactive configuration.
4| "/etc/zlogin", ".zlogin"| Login shell| Post-interactive login behavior.
Exit| ".zlogout", "/etc/zlogout"| Login shell exit| Logout behavior.

User startup files are located relative to "ZDOTDIR", which defaults to the home directory.

If ".zshenv" changes "ZDOTDIR", the initial ".zshenv" is still read from the original location. System file locations vary by platform.

6.2 Environment initialization

".zshenv" is loaded by scripts and other non-interactive invocations. It MUST remain minimal.

It MAY initialize approved environment defaults and paths, but MUST NOT load:

- Prompts or prompt themes.
- Interactive bindings or widgets.
- Completion enhancements.
- Terminal-dependent integrations.
- Expensive interactive plugins.

Environment initialization MUST NOT create directories or perform provisioning.

6.3 Interactive initialization

".zshrc" owns interactive initialization.

The current HETFS implementation follows this order:

1. Confirm that the shell is interactive.
2. Check the "HETFS_ZSH_DISABLE" control.
3. Prevent duplicate successful initialization.
4. Load required core modules:
   - Editor.
   - Shell options.
   - History.
   - Completion.
5. Load optional shell modules:
   - eza aliases.
   - General aliases.
   - Git aliases.
   - Docker aliases.
   - SSH aliases.
6. Load optional integrations:
   - Starship.
   - Zoxide.
   - Plugins.
   - fzf.
7. Load the required fallback prompt.
8. Mark initialization successful.

A missing or failing required module stops the remaining initialization and reports an error.

Missing optional modules are skipped. An optional module failure is reported without preventing subsequent optional modules from loading.

The fallback prompt is loaded after optional prompt integrations so it can provide a native fallback when Starship is unavailable or disabled.

6.4 Configuration precedence

Zsh MUST preserve existing user definitions according to the configuration ownership policy.

The intended "HETFS_CONFIG_PRECEDENCE" behavior is:

Value| Policy
"user"| Preserve existing user definitions.
"hetfs"| Give HETFS definitions precedence.
Unset| Use "user".
Invalid| Fall back to "user" and issue a diagnostic.

The exact implementation MUST use native Zsh behavior.

The current Zsh startup loader does not provide an equivalent local configuration stage to Bash. Documentation and compatibility claims MUST NOT imply that both shells currently provide identical override behavior.

6.5 Startup constraints

- ".zshenv" MUST remain safe for scripts.
- ".zshrc" MUST return immediately for non-interactive shells.
- Required and optional modules MUST remain separate.
- Repeated sourcing MUST NOT repeat successful initialization.
- Startup MUST NOT install, update, clone, or provision plugins.
- Plugin updates MUST remain explicit user actions.

Reference: "Zsh Startup Files" (https://zsh.sourceforge.io/Doc/Release/Files.html).

7. Fish Startup Lifecycle

Fish implementation is planned. The following requirements define its intended architecture.

7.1 Native startup files

Fish initialization includes:

1. Configuration snippets from "conf.d/".
2. System configuration.
3. User configuration.

The precise ordering and search locations depend on Fish version and installation.

Functions in "functions/" can autoload when invoked. Implementations SHOULD use this behavior rather than eagerly loading every function.

7.2 Execution contexts

Fish configuration can run in non-interactive shells.

Interactive behavior MUST be guarded using native context checks:

if status is-interactive
    # Prompt, bindings, completion enhancements, integrations.
end

if status is-login
    # Login-specific behavior.
end

7.3 Responsibilities

Location| Responsibility
"config.fish"| Main user configuration integration.
"conf.d/"| Small, explicitly deployed configuration snippets.
"functions/"| Autoloadable functions.

Shell Config MUST NOT claim system or vendor directories.

Reference: "Fish Configuration Files" (https://fishshell.com/docs/current/language.html#configuration).

8. PowerShell 7+ Startup Lifecycle

PowerShell profile lifecycle and deployment are owned by "HETFS PowerShell Profile" (https://github.com/hetfs/powershell-profile).

Shell Config MUST NOT establish a competing profile deployment mechanism.

8.1 Native profile order

PowerShell processes profiles in this order:

1. "$PROFILE.AllUsersAllHosts"
2. "$PROFILE.AllUsersCurrentHost"
3. "$PROFILE.CurrentUserAllHosts"
4. "$PROFILE.CurrentUserCurrentHost"

Profile paths vary by operating system, PowerShell installation, and host.

8.2 Ownership

The HETFS PowerShell Profile project owns:

- PowerShell 7+ profile lifecycle.
- Profile deployment.
- Profile configuration management.
- Profile entry-point behavior.

Shell Config MAY provide explicitly approved shell-side integration where an agreed cross-project contract exists.

It MUST NOT replace user profiles, create competing entry points, or load profiles through undocumented mechanisms.

8.3 Execution context

- "-NoProfile" disables profile loading.
- "-NonInteractive" disables interactive prompting but does not by itself prevent profiles from loading.
- Remoting and automation may use different hosts and execution contexts.
- Profile code MUST NOT assume terminal availability or interactive input.

Integration code MUST use tested checks for host capabilities, input and output redirection, invocation context, and remoting.

8.4 Execution policy

Execution policy can prevent profiles from running on Windows.

Startup MUST NOT modify execution policy or attempt to bypass it.

Reference: "PowerShell about_Profiles" (https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles).

9. Nushell Startup Lifecycle

Nushell implementation is planned. The following requirements define its intended architecture.

9.1 Native configuration files

File or location| Responsibility
"env.nu"| Environment variables, search paths, and platform settings.
"config.nu"| Commands, aliases, bindings, completion, prompt, and shell options.
Autoload directories| Modular configuration and commands.
"login.nu"| Login-specific behavior where supported.

"env.nu" loads before "config.nu".

Autoload behavior, login processing, and script or command invocation depend on Nushell version and startup options. Implementations MUST verify the exact behavior against the selected minimum version.

9.2 Rules

- Guard interactive behavior using "$nu.is-interactive".
- Use "$nu.is-login" for login-specific behavior.
- Preserve existing environment values unless an explicit policy authorizes an override.
- Do not assume POSIX shell semantics.
- Do not generate integration files during startup.
- Account for parse-time resolution of "source" paths when designing optional integrations.

Reference: "Nushell Configuration" (https://www.nushell.sh/book/configuration.html).

10. Environment and PATH Initialization

Follow "Environment Management" (./environment-management.md).

Environment initialization MUST:

- Run at the earliest appropriate native startup boundary.
- Preserve inherited values unless an explicit override is documented.
- Add approved "PATH" entries without duplicating existing entries.
- Preserve unrelated user entries and their ordering.
- Use native path representations.
- Avoid hardcoded user directories.
- Avoid creating missing directories.
- Keep session changes limited to the current process and its children.
- Remain independent of interactive initialization when scripts require the values.

A shell MUST NOT depend on interactive startup files to obtain environment values required by automation.

11. Interactive Initialization

Interactive configuration MAY initialize:

- Prompt providers and native fallback prompts.
- Completion and completion enhancements.
- Key bindings and widgets.
- Aliases and functions.
- Navigation, search, and history integrations.
- Optional plugins.

Each feature MUST have a documented owner, prerequisite, initialization order, disable control, and failure behavior.

A missing or failing optional feature MUST NOT prevent unrelated configuration from loading.

Terminal-dependent features MUST degrade gracefully when the current host does not support them.

12. Optional Integration Initialization

External tools are optional unless an explicit architectural decision makes a dependency mandatory.

Each integration MUST document:

Requirement| Description
Executable| Required command and discovery mechanism.
Shells| Shells in which the integration is available.
Platforms| Validated operating systems and environments.
Version| Minimum version or required capability.
Initialization| Native shell initialization mechanism.
Context| Interactive, login, or other execution requirements.
Ownership| Which project or application owns the integration.
Controls| Disable and override variables.
Failure behavior| Handling of missing tools and initialization failures.
Tests| Static and runtime validation.

Startup MUST NOT install, update, clone, or configure external applications.

Missing optional executables MUST be skipped safely. Initialization state MUST indicate successful setup, not merely an attempted invocation.

13. Startup Safety

Startup MUST NOT:

- Install or update software.
- Download dependencies or clone repositories.
- Execute untrusted remote scripts.
- Deploy configuration or modify unrelated files.
- Provision directories or perform destructive filesystem operations.
- Require administrative privileges or network access.
- Change persistent system settings.
- Modify external application configuration.
- Silently overwrite user-owned configuration.

Shell-managed history and cache writes are permitted when they follow the documented ownership and safety policies.

Non-interactive startup MUST NOT write unexpected messages, prompts, or terminal control sequences to standard output.

Diagnostics MUST NOT expose secrets.

14. Startup Performance

Initialization SHOULD minimize:

- External process execution.
- Repeated executable discovery.
- Filesystem scans.
- Package-manager queries.
- Unnecessary module loading.
- Repeated environment detection.
- Redundant work across startup stages.

Prefer native autoloading or deferred initialization when it does not make command behavior unpredictable.

Measure clean, interactive, login, and non-interactive startup separately. Include first-run and repeated-run measurements, with optional integrations enabled and disabled.

Numerical performance targets MUST be based on recorded baselines.

15. Error Handling and Diagnostics

Errors SHOULD be classified as:

- Required module failure.
- Missing prerequisite.
- Unsupported capability.
- Invalid configuration.
- Optional integration failure.
- Platform incompatibility.
- Permission failure.
- Execution-context mismatch.

Diagnostics SHOULD identify the component, explain the failure, and provide an actionable next step.

Required failures MUST NOT be silently suppressed.

Optional failures MUST remain isolated from unrelated initialization.

Configuration MUST preserve meaningful exit statuses and MUST NOT change the status of unrelated commands.

16. Validation Requirements

16.1 Execution contexts

Validation MUST cover applicable combinations of:

- Login and non-login shells.
- Interactive and non-interactive shells.
- Local and remote sessions.
- Supported operating systems and environments.
- Minimum and current shell versions.
- Configuration enabled and disabled.
- Optional integrations present and absent.

16.2 Static and runtime checks

Area| Required validation
Syntax| Native parser or syntax checker.
Initialization| File processing, order, module loading, and exit status.
Context| Login, interactive, and non-interactive behavior.
Environment| Variable preservation, "PATH" integrity, and propagation.
Ownership| User definitions and configuration boundaries.
Failure handling| Required and optional module failures.
Safety| No installation, provisioning, network access, or unintended file changes.
Performance| Startup overhead and repeated discovery.
Regression| Native shell behavior and automation compatibility.

16.3 Platform evidence

Native Windows, WSL, MSYS2, and Git Bash are distinct validation environments.

A result from one environment MUST NOT be used as evidence for another.

Record:

- Shell and version.
- Operating system and version.
- Environment and architecture.
- Startup context.
- Command and test.
- Outcome and exit status.
- Skipped checks and limitations.
- Date of validation.

A test passes only if it was executed successfully. The existence of a test script does not establish a passing result.

17. Architectural Constraints

1. Each shell uses native startup mechanisms.
2. Login and interactive contexts remain independent.
3. Non-interactive execution does not load unnecessary interactive features.
4. User values and unrelated "PATH" entries are preserved.
5. Optional integrations check prerequisites and fail independently.
6. Startup never installs, downloads, deploys, or provisions.
7. Exit statuses remain meaningful.
8. System, vendor, application, and externally managed configuration remain outside Shell Config ownership.
9. No cross-shell runtime dependencies or shared alias registry are introduced.
10. Initialization state reflects successful execution.
11. Configuration precedence is implemented natively.
12. Compatibility claims require validation evidence.
13. PowerShell profile lifecycle remains owned by HETFS PowerShell Profile.

18. Outstanding Decisions

- [ ] Final entry-point and module-loading contracts for each shell.
- [ ] Equivalent local configuration behavior for Zsh.
- [ ] Fish, PowerShell, and Nushell implementation-specific startup contracts.
- [ ] Cross-project integration contract for PowerShell.
- [ ] Common diagnostic requirements with native implementations.
- [ ] Startup performance baselines and targets.
- [ ] Minimum versions for Zsh, Fish, and Nushell.
- [ ] Platform-specific validation coverage.
- [ ] Automated startup regression coverage.

Resolve decisions before implementation depends on them. Track implementation progress separately from architectural requirements.

19. Acceptance Criteria

- [ ] Native startup files and order are documented for all five shells.
- [ ] Implemented behavior is distinguished from planned requirements.
- [ ] Login, interactive, and non-interactive contexts are explicit.
- [ ] Environment and "PATH" boundaries are defined.
- [ ] Required and optional initialization are separated.
- [ ] Configuration precedence is documented without claiming unsupported parity.
- [ ] PowerShell profile ownership belongs to HETFS PowerShell Profile.
- [ ] Startup safety and deployment separation are explicit.
- [ ] Performance and error-handling requirements are testable.
- [ ] Validation covers applicable contexts and platforms.
- [ ] Outstanding architectural decisions are tracked.

20. References

- "Bash Startup Files" (https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html)
- "Zsh Startup Files" (https://zsh.sourceforge.io/Doc/Release/Files.html)
- "Fish Configuration Files" (https://fishshell.com/docs/current/language.html#configuration)
- "PowerShell about_Profiles" (https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)
- "Nushell Configuration" (https://www.nushell.sh/book/configuration.html)
- "Configuration Contract" (./configuration-contract.md)
- "Environment Management" (./environment-management.md)
- "Shell and Platform Support" (./shell-and-platform.md)
- "Repository Boundaries" (./repository-boundaries.md)
- "HETFS PowerShell Profile" (https://github.com/hetfs/powershell-profile)

---

HETFS LTD. Code for a Brighter Future.
