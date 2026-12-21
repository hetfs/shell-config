<div align="center">
    
# Startup Lifecycle

Predictable initialization. Native startup behavior. Safe execution.

</div>Project: HETFS Shell Config
Document: Startup Lifecycle
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

---

1. Purpose

This document defines the startup lifecycle and initialization requirements for HETFS Shell Config.

It describes how shell configuration is initialized across the five officially supported shells:

- "Bash" (https://www.gnu.org/software/bash/)
- "Zsh" (https://www.zsh.org/)
- "Fish" (https://fishshell.com/)
- "PowerShell 7+" (https://github.com/PowerShell/PowerShell)
- "Nushell" (https://www.nushell.sh/)

It establishes:

- Native startup files and their responsibilities.
- Login and interactive execution contexts.
- Startup file loading order.
- Configuration initialization boundaries.
- Environment and "PATH" initialization.
- Interactive feature initialization.
- Non-interactive execution requirements.
- Startup safety and performance requirements.
- Validation requirements for startup behavior.

The objective is to provide predictable shell initialization without interfering with native shell behavior, automation, or user-owned configuration.

2. Startup Design Principles

2.1 Preserve native startup behavior

Each shell MUST use its native startup mechanism.

Shell Config MUST NOT force all supported shells to use an identical startup file structure.

The implementation MUST respect the shell's native configuration paths, loading order, and execution context.

2.2 Separate environment and interactive initialization

Environment initialization and interactive configuration MUST be treated as separate responsibilities.

Environment initialization may be required by scripts and automation.

Interactive initialization includes features such as:

- Prompt configuration.
- Command-line key bindings.
- Interactive completion enhancements.
- Interactive search tools.
- Session-specific navigation helpers.

Interactive features MUST NOT be initialized unnecessarily in non-interactive execution contexts.

2.3 Minimize startup work

Startup MUST remain lightweight.

Configuration MUST avoid unnecessary:

- External process creation.
- Filesystem scanning.
- Package-manager queries.
- Network operations.
- Application discovery.
- Repeated initialization.

Optional integrations SHOULD be initialized only when their functionality is needed.

2.4 Preserve user control

Startup MUST NOT silently modify persistent user or system configuration.

It MUST NOT install software, update applications, download dependencies, or overwrite user-owned files.

2.5 Support independent execution

Each supported shell MUST remain usable without requiring another shell's configuration to be initialized first.

Shell Config MUST NOT depend on a specific terminal emulator or operating system installer.

3. Execution Contexts

Shell startup behavior depends on how the shell is invoked.

The following execution contexts MUST be considered.

3.1 Login shell

A login shell is generally started as part of a user login session.

Depending on the shell and operating system, it may initialize environment settings required by applications launched during that session.

Typical responsibilities include:

- Session-level environment configuration.
- User-specific executable paths.
- Login-specific initialization.
- Platform-specific session integration.

Login behavior MUST be implemented using the target shell's native mechanisms.

3.2 Interactive shell

An interactive shell provides a command-line environment intended for direct user interaction.

Typical responsibilities include:

- Prompt initialization.
- Interactive completion.
- Key bindings.
- Navigation helpers.
- Interactive application integrations.
- User-facing aliases and functions.

Interactive initialization MUST be isolated from non-interactive execution.

3.3 Non-interactive shell

A non-interactive shell executes commands without providing a normal interactive command-line session.

Examples include:

- Shell scripts.
- Build automation.
- CI workflows.
- Remote command execution.
- Command substitution.
- Application subprocesses.

Non-interactive startup MUST avoid unnecessary interactive configuration.

It MUST NOT emit unexpected output that could interfere with scripts, pipelines, command substitution, or machine-readable output.

3.4 Login and interactive are independent properties

Login and interactive are not interchangeable.

A shell can be:

- Interactive and login.
- Interactive and non-login.
- Non-interactive and login.
- Non-interactive and non-login.

Not every shell uses these classifications in exactly the same way.

The implementation MUST use native shell checks rather than assuming that one startup condition implies another.

4. Logical Startup Lifecycle

The following sequence defines the logical lifecycle for Shell Config.

flowchart TD
    A["Shell process starts"] --> B["Native startup processing"]
    B --> C["Detect execution context"]
    C --> D["Initialize required environment"]
    D --> E["Configure PATH"]
    E --> F["Load core shell configuration"]
    F --> G{"Interactive session?"}
    G -->|Yes| H["Load interactive modules"]
    G -->|No| I["Skip interactive modules"]
    H --> J["Initialize available integrations"]
    I --> K["Complete initialization"]
    J --> K
    K --> L["Shell ready for execution"]

This is a logical architecture, not a shared loader implementation.

Each shell MUST preserve its native startup sequence, including shell-specific processing that occurs before or after user configuration files.

4.1 Startup stages

Stage| Responsibility
Process initialization| Shell starts and processes invocation options
Native startup| Shell reads applicable system and user startup files
Context detection| Determine login, interactive, and platform conditions
Environment initialization| Configure required session variables
"PATH" initialization| Configure executable search paths
Core initialization| Load essential shell functionality
Interactive initialization| Load user-facing interactive features
Optional integrations| Initialize available external tools
Completion| Shell becomes ready for commands

4.2 Initialization order

The implementation MUST document the actual loading order for each shell.

Modules MUST NOT rely on accidental ordering or undocumented side effects.

An optional module MUST NOT be allowed to prevent unrelated configuration from loading.

5. Bash Startup Lifecycle

Bash uses different startup files depending on whether it is interactive, a login shell, or non-interactive.

5.1 Native startup files

File| Responsibility
"/etc/profile"| System-wide login initialization
"~/.bash_profile"| User login initialization
"~/.bash_login"| Alternative user login initialization
"~/.profile"| Alternative user login initialization
"~/.bashrc"| Interactive non-login initialization
"~/.bash_logout"| Login-shell exit initialization
"BASH_ENV"| Startup file selected for non-interactive Bash execution

For login shells, Bash reads the first available and readable file from:

- "~/.bash_profile"
- "~/.bash_login"
- "~/.profile"

It does not automatically read all three.

An interactive non-login Bash shell reads "~/.bashrc".

5.2 Login interactive startup

The normal login sequence is:

1. Read "/etc/profile", if available.
2. Read the first available user login file.
3. Execute any configuration explicitly sourced by those files.
4. Initialize the interactive session.

A user login file commonly sources "~/.bashrc" to share interactive configuration between login and non-login shells.

Shell Config MUST NOT assume that this relationship already exists.

Any integration with a user login file MUST respect its existing contents and ownership.

5.3 Interactive non-login startup

The normal sequence is:

1. Bash starts.
2. Bash reads "~/.bashrc", if available.
3. The configuration initializes interactive behavior.
4. Bash presents its command prompt.

Interactive configuration SHOULD be placed behind the native startup boundary that is appropriate for this execution context.

5.4 Non-interactive startup

Non-interactive Bash normally does not read "~/.bashrc".

However, it may read the file specified by "BASH_ENV".

Bash also has special startup behavior for certain remote-shell invocations.

Shell Config MUST NOT assume that every non-interactive Bash process skips all startup configuration.

The implementation MUST account for:

- "BASH_ENV".
- Login invocation options.
- Remote-shell startup behavior.
- POSIX compatibility mode.
- Invocation as "sh".

The default Shell Config behavior MUST avoid adding expensive interactive initialization to these execution paths.

5.5 Recommended Bash responsibilities

Startup boundary| Shell Config responsibility
Login configuration| Login-specific environment behavior, where explicitly integrated
Interactive configuration| Functions, aliases, completion, prompt, and interactive integrations
Non-interactive configuration| Only explicitly required lightweight behavior
Logout configuration| No default responsibility

Bash startup implementation MUST preserve existing user login configuration and avoid assuming ownership of system-wide startup files.

Reference: "GNU Bash Reference Manual — Startup Files" (https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html)

6. Zsh Startup Lifecycle

Zsh has a distinct startup sequence with separate files for environment, login, interactive, and login-completion initialization.

6.1 Native startup files

File| Responsibility
"/etc/zshenv"| System-wide environment initialization
"$ZDOTDIR/.zshenv"| User environment initialization
"/etc/zprofile"| System-wide login initialization
"$ZDOTDIR/.zprofile"| User login initialization
"/etc/zshrc"| System-wide interactive initialization
"$ZDOTDIR/.zshrc"| User interactive initialization
"/etc/zlogin"| System-wide post-interactive login initialization
"$ZDOTDIR/.zlogin"| User post-interactive login initialization
"$ZDOTDIR/.zlogout"| User login-shell logout initialization
"/etc/zlogout"| System-wide login-shell logout initialization

"$ZDOTDIR" determines the directory used for user Zsh startup files. If it is not configured, Zsh normally uses the user's home directory.

6.2 Startup sequence

Zsh processes the applicable startup files in this order:

1. "/etc/zshenv"
2. "$ZDOTDIR/.zshenv"
3. "/etc/zprofile", for login shells
4. "$ZDOTDIR/.zprofile", for login shells
5. "/etc/zshrc", for interactive shells
6. "$ZDOTDIR/.zshrc", for interactive shells
7. "/etc/zlogin", for login shells
8. "$ZDOTDIR/.zlogin", for login shells

The logout files are processed when a login shell exits.

6.3 Environment initialization

".zshenv" is processed for normal Zsh invocations, including non-interactive shells.

It MUST remain lightweight.

Shell Config MUST NOT place prompt initialization, interactive key bindings, or expensive external integrations in ".zshenv".

Only essential environment configuration should be considered for this startup boundary.

6.4 Login initialization

".zprofile" is the appropriate user-level boundary for login-specific configuration.

Shell Config MAY use this boundary for explicitly approved login environment behavior.

It MUST NOT assume that ".zprofile" runs for every Zsh session.

6.5 Interactive initialization

".zshrc" is the appropriate user-level boundary for interactive configuration.

It MAY initialize:

- Completion systems.
- Interactive key bindings.
- Prompt integrations.
- Navigation helpers.
- Interactive search integrations.
- User-facing functions and aliases.

6.6 Post-login initialization

".zlogin" runs after the interactive startup file in login shells.

It MUST NOT be treated as a replacement for ".zshrc".

Shell Config SHOULD avoid using ".zlogin" for normal interactive features.

6.7 Recommended Zsh responsibilities

Startup boundary| Shell Config responsibility
".zshenv"| Minimal environment configuration
".zprofile"| Login-specific environment behavior
".zshrc"| Interactive shell configuration
".zlogin"| No default responsibility
".zlogout"| No default responsibility

The "RCS" and "GLOBAL_RCS" options can affect startup file processing. Shell Config MUST NOT modify these options without a documented requirement.

Reference: "Zsh Manual — Startup/Shutdown Files" (https://zsh.sourceforge.io/Doc/Release/Files.html)

7. Fish Startup Lifecycle

Fish uses a different configuration model from Bash and Zsh.

Its configuration files are processed on every shell startup, regardless of whether the shell is interactive or a login shell.

7.1 Native startup locations

Location| Responsibility
System configuration directory| System-wide configuration
Vendor configuration directory| Application and package-manager integrations
"~/.config/fish/conf.d/"| User configuration snippets
"~/.config/fish/config.fish"| Main user configuration
"~/.config/fish/functions/"| Autoloadable user functions

The configuration directory can be affected by "XDG_CONFIG_HOME".

The exact system and vendor configuration locations can vary by platform and installation.

7.2 Startup sequence

Fish processes applicable configuration snippets before the main user configuration file.

The general sequence includes:

1. System configuration.
2. Vendor configuration snippets.
3. User configuration snippets in "conf.d/".
4. User "config.fish".
5. Function autoloading when functions are invoked.

Configuration snippets are processed in filename order within their respective directories.

The main user configuration file is processed after the snippets, allowing user configuration to override earlier settings.

7.3 Interactive initialization

Fish provides native context checks:

status --is-interactive
status --is-login

Interactive-only configuration MUST use the appropriate check.

Examples include:

- Prompt initialization.
- Interactive key bindings.
- Command-line widgets.
- Interactive search integrations.

7.4 Login initialization

Login-specific configuration MUST use "status --is-login".

Shell Config MUST NOT assume that every Fish shell is a login shell.

7.5 Non-interactive initialization

Because Fish processes configuration files in non-interactive contexts, configuration MUST explicitly separate interactive behavior.

Non-interactive initialization MUST avoid:

- Prompt rendering.
- Interactive key bindings.
- Terminal-dependent commands.
- Unnecessary output.
- Expensive interactive integrations.

7.6 Function autoloading

Fish supports function autoloading from configured function directories.

Shell Config SHOULD use native function autoloading where it improves startup performance and module organization.

It MUST avoid loading every optional function eagerly when native autoloading provides a more efficient approach.

7.7 Recommended Fish responsibilities

Startup boundary| Shell Config responsibility
System and vendor configuration| No ownership by default
"conf.d/"| Small, clearly scoped startup snippets where explicitly deployed
"config.fish"| Main user configuration integration
"functions/"| Autoloadable shell functions
Interactive context| Prompt, key bindings, and interactive integrations
Login context| Explicit login-specific behavior

Shell Config MUST NOT assume ownership of system-wide Fish configuration or vendor directories.

Reference: "Fish Documentation — Configuration Files" (https://fishshell.com/docs/current/language.html#configuration)

8. PowerShell 7+ Startup Lifecycle

PowerShell uses profile scripts to initialize user and host-specific environments.

PowerShell profile management belongs to the dedicated "pwsh-config" project.

Shell Config MUST respect that ownership boundary.

8.1 Native profile locations

PowerShell supports four standard profile scopes.

Profile| Scope
"$PROFILE.AllUsersAllHosts"| All users and all hosts
"$PROFILE.AllUsersCurrentHost"| All users and current host
"$PROFILE.CurrentUserAllHosts"| Current user and all hosts
"$PROFILE.CurrentUserCurrentHost"| Current user and current host

The actual paths depend on the operating system and PowerShell installation.

Host applications may also provide additional host-specific profiles.

The "$PROFILE" automatic variable exposes the profile paths for the current session.

8.2 Startup sequence

PowerShell executes applicable profiles in this order:

1. All Users, All Hosts.
2. All Users, Current Host.
3. Current User, All Hosts.
4. Current User, Current Host.

The final profile provides the last opportunity to apply session-specific settings.

8.3 Profile ownership

The "pwsh-config" project owns dedicated PowerShell profile management.

Shell Config MUST NOT:

- Replace PowerShell profile files.
- Create competing profile entry points.
- Manage profile installation or deployment.
- Override profile ownership.
- Introduce undocumented profile loading behavior.

Any integration MUST follow an explicitly documented contract.

8.4 Interactive and non-interactive execution

PowerShell profiles are normally processed during session startup unless profile loading is disabled.

The "-NoProfile" parameter prevents profile execution.

The "-NonInteractive" parameter changes how PowerShell handles interactive prompts. It does not, by itself, guarantee that profile scripts will not run.

Therefore, profile code MUST NOT assume that every PowerShell process provides an interactive terminal.

Interactive features MUST use explicit, tested execution-context checks appropriate to the supported PowerShell hosts.

These checks must account for:

- Host capabilities.
- Availability of interactive input and output.
- Invocation mode.
- Remote execution.
- Automation requirements.

8.5 Remote sessions

Remote PowerShell sessions require additional care.

Profile behavior can differ depending on how the remote session is created and which host or remoting mechanism is used.

Configuration MUST NOT assume that a local interactive profile is available or appropriate in every remote session.

8.6 Execution policy

PowerShell execution policy can affect whether profile scripts execute.

Shell Config MUST NOT silently change the user's execution policy during startup.

Execution policy configuration and profile deployment MUST remain separate responsibilities.

8.7 Recommended PowerShell responsibilities

Startup boundary| Shell Config responsibility
All Users profiles| No ownership
Current User profiles| No ownership of profile lifecycle
Host-specific profiles| No ownership
Session-level shell behavior| Integration through an approved contract
Interactive features| Conditional initialization through the approved integration
Non-interactive execution| Avoid terminal-dependent behavior

Reference: "Microsoft Learn — about_Profiles" (https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)

9. Nushell Startup Lifecycle

Nushell uses dedicated environment, configuration, and login files.

It also supports vendor and user autoload directories.

9.1 Native startup files

File or location| Responsibility
"env.nu"| Environment initialization
"config.nu"| General shell configuration
"login.nu"| Login-specific initialization
Vendor autoload directories| Application and package-manager configuration
User autoload directories| User-defined modules, commands, and configuration

Nushell resolves its configuration paths through its native configuration directory and environment settings.

The exact paths can vary by operating system and installation.

9.2 Startup sequence

Nushell processes its environment and configuration files during startup.

The general sequence is:

1. Initialize the Nushell process.
2. Resolve the configuration directory and startup paths.
3. Load applicable environment configuration from "env.nu".
4. Load applicable configuration from "config.nu".
5. Load login-specific configuration when login startup applies.
6. Make autoloadable modules and commands available.
7. Complete shell initialization.

The exact loading behavior depends on invocation options and the Nushell version.

Shell Config MUST follow the native startup behavior of the supported Nushell release rather than assuming that all configuration files are loaded in every execution context.

9.3 Environment initialization

"env.nu" is the primary boundary for environment configuration.

It MAY define:

- Environment variables.
- Executable search paths.
- Platform-specific environment settings.
- Session-level environment behavior.

Environment configuration MUST remain lightweight and MUST preserve existing user values unless an override is documented.

9.4 General configuration

"config.nu" is the primary boundary for general Nushell behavior.

It MAY define:

- Commands and aliases.
- Custom key bindings.
- Completion behavior.
- Prompt configuration.
- Interactive integrations.
- Shell options.

Interactive-only behavior MUST use appropriate native context checks.

9.5 Login initialization

"login.nu" provides a dedicated login initialization boundary.

Shell Config MAY use it for explicitly required login-specific behavior.

It MUST NOT assume that every Nushell invocation is a login session.

9.6 Autoload directories

Nushell supports autoload directories for user and vendor configuration.

Shell Config SHOULD use native autoload mechanisms where they provide clear module separation and reduce unnecessary startup work.

Autoloaded components MUST have documented responsibilities and MUST NOT introduce unexpected behavior when invoked.

9.7 Non-interactive execution

Non-interactive Nushell execution MUST remain suitable for scripts and automation.

Configuration MUST avoid:

- Prompt rendering.
- Terminal-dependent commands.
- Unnecessary interactive output.
- Interactive-only key bindings.
- Expensive optional integrations.

Environment initialization required by scripts MUST remain separate from interactive behavior.

9.8 Recommended Nushell responsibilities

Startup boundary| Shell Config responsibility
"env.nu"| Required environment initialization
"config.nu"| General shell configuration
"login.nu"| Explicit login-specific behavior
User autoload directories| Modular user-level configuration
Vendor autoload directories| No ownership by default
Interactive context| Prompt, key bindings, and interactive integrations

Shell Config MUST NOT assume ownership of system-wide or vendor-managed Nushell configuration.

Reference: "Nushell Documentation" (https://www.nushell.sh/book/)

10. Environment and PATH Initialization

Environment initialization establishes the variables and executable search paths required by the shell configuration.

10.1 Environment variables

Environment initialization MUST:

- Preserve existing values unless an explicit override is documented.
- Avoid unnecessary variable creation.
- Use platform-appropriate values.
- Avoid conflicting assignments.
- Document variables introduced by the project.
- Avoid exposing credentials or sensitive information.

Environment changes MUST remain scoped to the current shell process and its child processes unless an explicitly documented deployment mechanism establishes otherwise.

10.2 PATH management

"PATH" modifications MUST be safe and predictable.

The implementation MUST:

- Preserve existing entries.
- Avoid duplicate entries.
- Respect platform-specific path separators.
- Avoid hardcoded user-specific directories.
- Check directory availability where appropriate.
- Avoid unnecessary filesystem operations.

The implementation MUST NOT silently remove user-defined entries.

10.3 Shell-specific environment behavior

Environment variable and path handling MUST use the native mechanisms of each supported shell.

The project MUST NOT assume that environment variables, path lists, or assignment syntax are identical across shells.

10.4 Initialization boundaries

Environment initialization MUST occur at the earliest appropriate native startup boundary without introducing unnecessary work into non-interactive execution.

Interactive configuration MUST NOT be required to establish environment values needed by scripts or automation.

11. Interactive Initialization

Interactive initialization provides functionality intended for direct user interaction.

11.1 Prompt initialization

Prompt initialization MUST:

- Run only in appropriate interactive contexts.
- Detect executable availability.
- Avoid assuming a specific terminal emulator.
- Preserve documented user preferences.
- Fail safely when the prompt engine is unavailable.

11.2 Completion

Completion configuration MUST use the native completion system of the target shell.

Optional completion enhancements MUST NOT prevent the shell's normal completion behavior from working.

11.3 Key bindings

Key bindings MUST respect native shell behavior.

Configuration MUST avoid unnecessary conflicts with existing bindings.

11.4 Interactive integrations

Interactive integrations MAY include:

- Fuzzy finding.
- Directory navigation.
- Command history enhancements.
- Terminal-aware utilities.
- Interactive search tools.

Each integration MUST verify its prerequisites before initialization.

A failure in one integration MUST NOT prevent unrelated interactive functionality from loading.

11.5 Terminal compatibility

Interactive configuration MUST NOT assume that all terminals support identical capabilities.

Terminal-specific behavior MUST be detected or explicitly documented.

12. Optional Integration Initialization

External tools are optional integration targets.

Their installation, updates, and native configuration management remain outside the scope of Shell Config.

12.1 Integration discovery

Before initializing an integration, configuration MUST verify that the required executable is available.

Detection MUST:

- Use native shell discovery mechanisms.
- Avoid hardcoded installation paths.
- Account for platform differences.
- Handle missing executables safely.
- Avoid repeated expensive discovery operations.

12.2 Initialization behavior

Each integration MUST define:

- Required executable.
- Supported shells.
- Supported platforms.
- Required version or capability.
- Native initialization mechanism.
- Interactive or non-interactive requirements.
- Failure behavior.
- Validation requirements.

12.3 Missing integrations

When an optional tool is unavailable:

- Skip its initialization.
- Preserve normal shell functionality.
- Avoid automatic installation.
- Avoid unnecessary error output.

12.4 Integration isolation

Each integration MUST operate independently.

A failure in one optional integration MUST NOT prevent unrelated integrations from loading.

13. Startup Safety

Normal shell startup MUST be safe, predictable, and non-destructive.

13.1 Prohibited startup operations

Normal startup MUST NOT:

- Install software.
- Update packages.
- Download remote dependencies.
- Execute untrusted remote scripts.
- Modify unrelated configuration files.
- Perform destructive filesystem operations.
- Require administrative privileges.
- Change persistent system configuration.
- Depend on network connectivity.

13.2 Output discipline

Non-interactive startup MUST NOT produce unexpected output.

Configuration MUST avoid writing informational messages, prompts, progress indicators, or terminal control sequences into standard output when they could interfere with scripts and pipelines.

Errors SHOULD be reported through an appropriate diagnostic channel without exposing sensitive information.

13.3 Environment preservation

Startup MUST preserve existing user environment settings unless an intentional override is documented.

The configuration MUST NOT unexpectedly change:

- Existing environment variables.
- Native shell behavior.
- Unrelated executable search paths.
- Application-specific environment settings.
- User-defined functions or aliases.

13.4 Failure isolation

An optional module failure MUST NOT prevent unrelated configuration from loading.

Required configuration failures MUST be reported clearly.

The shell MUST remain usable wherever the failure does not prevent normal shell operation.

14. Startup Performance

Startup performance is an architectural requirement.

14.1 Performance constraints

Configuration SHOULD minimize:

- External process creation.
- Repeated executable discovery.
- Filesystem scanning.
- Redundant environment calculations.
- Expensive command substitutions.
- Unnecessary module loading.
- Network-dependent initialization.

14.2 Lazy initialization

Optional functionality SHOULD be loaded only when required.

Native autoloading and deferred initialization SHOULD be preferred when they reduce startup cost without compromising predictable behavior.

14.3 Measurement

Startup performance MUST be evaluated in representative environments.

Measurements SHOULD distinguish:

- Clean shell startup.
- Interactive startup.
- Login startup.
- Non-interactive execution.
- Startup with optional integrations available.
- Startup with optional integrations unavailable.

Numerical performance targets MUST be established only after baseline measurements.

15. Error Handling and Diagnostics

Startup errors must be understandable and actionable.

15.1 Error categories

Errors SHOULD be classified as:

- Required initialization failures.
- Missing prerequisites.
- Unsupported capabilities.
- Invalid configuration.
- Optional integration failures.
- Platform-specific failures.

15.2 Diagnostic requirements

Diagnostics SHOULD:

- Identify the affected component.
- Explain the failure.
- Avoid exposing secrets.
- Avoid unnecessary startup noise.
- Distinguish required failures from optional failures.

15.3 Exit status preservation

Configuration MUST NOT unexpectedly change the exit status of unrelated shell operations.

Initialization components and helper functions MUST preserve meaningful exit codes.

Non-interactive execution MUST remain predictable when optional configuration fails.

16. Validation Requirements

Startup behavior MUST be validated for each supported shell.

16.1 Startup context validation

Tests MUST cover applicable combinations of:

- Login and non-login execution.
- Interactive and non-interactive execution.
- Local and remote sessions where supported.
- Supported operating systems.
- Supported shell versions.

Not every combination applies identically to every shell. Tests MUST reflect native shell behavior.

16.2 Initialization validation

Verify:

- Correct native startup file processing.
- Expected initialization order.
- Environment variable preservation.
- "PATH" integrity.
- Interactive feature isolation.
- Optional integration detection.
- Module failure isolation.

16.3 Non-interactive validation

Verify:

- No unexpected standard output.
- No prompt initialization.
- No interactive key binding initialization.
- No unnecessary terminal-dependent commands.
- No automatic installation or network access.
- Meaningful exit status preservation.

16.4 Performance validation

Measure startup behavior under representative conditions.

Tests SHOULD identify regressions caused by:

- Additional external processes.
- Repeated discovery operations.
- Expensive initialization.
- Unnecessary module loading.

16.5 Regression validation

Verify that startup changes do not:

- Break native shell behavior.
- Override user-owned configuration unexpectedly.
- Introduce duplicate "PATH" entries.
- Load interactive features in inappropriate contexts.
- Prevent shell scripts or automation from running.

16.6 Platform validation

Configuration MUST be tested against its declared shell and platform compatibility.

Passing validation on one operating system does not establish compatibility on another.

17. Architectural Constraints

The following constraints are mandatory:

1. Each supported shell MUST use its native startup mechanisms.
2. Shell-specific startup behavior MUST remain isolated.
3. Login and interactive contexts MUST be treated as separate properties.
4. Interactive-only features MUST NOT be initialized unnecessarily in non-interactive execution.
5. Environment initialization MUST preserve existing user values unless an override is documented.
6. "PATH" modifications MUST preserve existing entries and avoid duplicates.
7. Optional integrations MUST verify their prerequisites before initialization.
8. Optional integration failures MUST NOT prevent unrelated configuration from loading.
9. Normal startup MUST NOT install, update, or download dependencies.
10. Startup MUST NOT perform destructive filesystem operations.
11. Non-interactive execution MUST NOT produce unexpected output.
12. Startup MUST preserve meaningful exit statuses.
13. Shell Config MUST NOT assume ownership of system-wide or vendor-managed configuration.
14. PowerShell profile lifecycle management MUST remain outside Shell Config.
15. External tool installation, updates, and native configuration management MUST remain outside repository scope.
16. Startup behavior MUST have appropriate validation coverage.

18. Future Startup Decisions

The following implementation details remain open until the relevant architecture decisions are finalized:

- Repository directory structure.
- Shell-specific entry point locations.
- Startup integration and deployment mechanisms.
- Module loading strategy.
- Environment initialization boundaries.
- Optional integration loading strategy.
- Diagnostic and logging conventions.
- Startup performance targets.
- Supported shell version baselines.
- Platform-specific startup requirements.

These decisions MUST be documented before implementation depends on them.

19. Acceptance Criteria

This document is accepted when:

- Native startup behavior is documented for all five supported shells.
- Login, interactive, and non-interactive execution contexts are distinguished.
- Startup file responsibilities are defined.
- Environment and "PATH" initialization requirements are established.
- Interactive initialization boundaries are explicit.
- Optional integration behavior is documented.
- Startup safety requirements are defined.
- Performance requirements are established.
- Error handling and diagnostics are documented.
- Validation requirements cover applicable startup contexts.
- Repository scope and configuration ownership boundaries are respected.
- Outstanding implementation decisions are tracked.

---

<div align="center">HETFS LTD. — Code for a Brighter Future

</div>
