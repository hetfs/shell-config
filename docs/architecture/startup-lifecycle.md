# Startup Lifecycle

**Project:** HETFS Shell Config
**Document:** Startup Lifecycle
**Status:** Proposed
**Version:** 1.0
**Last Updated:** 2026-12-21

---

## 1. Purpose

This document defines the startup lifecycle and initialization requirements for HETFS Shell Config.

It describes how shell configuration is initialized across the five officially supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Zsh](https://www.zsh.org/)
- [Fish](https://fishshell.com/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Nushell](https://www.nushell.sh/)

It establishes:

- Native startup files and their responsibilities.
- Login and interactive execution contexts.
- Startup file loading order.
- Configuration initialization boundaries.
- Environment and `PATH` initialization.
- Interactive feature initialization.
- Non-interactive execution requirements.
- Startup safety and performance requirements.
- Validation requirements for startup behavior.

The objective is to provide predictable shell initialization without interfering with native shell behavior, automation, or user-owned configuration.

## 2. Startup Design Principles

### 2.1 Preserve native startup behavior

Each shell MUST use its native startup mechanism.

Shell Config MUST NOT force all supported shells to use an identical startup file structure.

The implementation MUST respect the shell's native configuration paths, loading order, and execution context.

### 2.2 Separate environment and interactive initialization

Environment initialization and interactive configuration MUST be treated as separate responsibilities.

Environment initialization may be required by scripts and automation.

Interactive initialization includes features such as:

- Prompt configuration.
- Command-line key bindings.
- Interactive completion enhancements.
- Interactive search tools.
- Session-specific navigation helpers.

Interactive features MUST NOT be initialized unnecessarily in non-interactive execution contexts.

### 2.3 Minimize startup work

Startup MUST remain lightweight.

Configuration MUST avoid unnecessary:

- External process creation.
- Filesystem scanning.
- Package-manager queries.
- Network operations.
- Application discovery.
- Repeated initialization.

Optional integrations SHOULD be initialized only when their functionality is needed.

### 2.4 Preserve user control

Startup MUST NOT silently modify persistent user or system configuration.

It MUST NOT install software, update applications, download dependencies, or overwrite user-owned files.

### 2.5 Support independent execution

Each supported shell MUST remain usable without requiring another shell's configuration to be initialized first.

Shell Config MUST NOT depend on a specific terminal emulator or operating system installer.

## 3. Execution Contexts

Shell startup behavior depends on how the shell is invoked.

The following execution contexts MUST be considered.

### 3.1 Login shell

A login shell is generally started as part of a user login session.

Depending on the shell and operating system, it may initialize environment settings required by applications launched during that session.

Typical responsibilities include:

- Session-level environment configuration.
- User-specific executable paths.
- Login-specific initialization.
- Platform-specific session integration.

Login behavior MUST be implemented using the target shell's native mechanisms.

### 3.2 Interactive shell

An interactive shell provides a command-line environment intended for direct user interaction.

Typical responsibilities include:

- Prompt initialization.
- Interactive completion.
- Key bindings.
- Navigation helpers.
- Interactive application integrations.
- User-facing aliases and functions.

Interactive initialization MUST be isolated from non-interactive execution.

### 3.3 Non-interactive shell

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

### 3.4 Login and interactive are independent properties

Login and interactive are not interchangeable.

A shell can be:

- Interactive and login.
- Interactive and non-login.
- Non-interactive and login.
- Non-interactive and non-login.

Not every shell uses these classifications in exactly the same way.

The implementation MUST use native shell checks rather than assuming that one startup condition implies another.

## 4. Logical Startup Lifecycle

The following sequence defines the logical lifecycle for Shell Config.

```mermaid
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
```

This is a logical architecture, not a shared loader implementation.

Each shell MUST preserve its native startup sequence, including shell-specific processing that occurs before or after user configuration files.

### 4.1 Startup stages

| Stage | Responsibility |
| --- | --- |
| Process initialization | Shell starts and processes invocation options |
| Native startup | Shell reads applicable system and user startup files |
| Context detection | Determine login, interactive, and platform conditions |
| Environment initialization | Configure required session variables |
| `PATH` initialization | Configure executable search paths |
| Core initialization | Load essential shell functionality |
| Interactive initialization | Load user-facing interactive features |
| Optional integrations | Initialize available external tools |
| Completion | Shell becomes ready for commands |

### 4.2 Initialization order

The implementation MUST document the actual loading order for each shell.

Modules MUST NOT rely on accidental ordering or undocumented side effects.

An optional module MUST NOT be allowed to prevent unrelated configuration from loading.

## 5. Bash Startup Lifecycle

Bash uses different startup files depending on whether it is interactive, a login shell, or non-interactive.

### 5.1 Native startup files

| File | Responsibility |
| --- | --- |
| `/etc/profile` | System-wide login initialization |
| `~/.bash_profile` | User login initialization |
| `~/.bash_login` | Alternative user login initialization |
| `~/.profile` | Alternative user login initialization |
| `~/.bashrc` | Interactive non-login initialization |
| `~/.bash_logout` | Login-shell exit initialization |
| `BASH_ENV` | Startup file selected for non-interactive Bash execution |

For login shells, Bash reads the first available and readable file from:

- `~/.bash_profile`
- `~/.bash_login`
- `~/.profile`

It does not automatically read all three.

An interactive non-login Bash shell reads `~/.bashrc`.

### 5.2 Login interactive startup

The normal login sequence is:

1. Read `/etc/profile`, if available.
2. Read the first available user login file.
3. Execute any configuration explicitly sourced by those files.
4. Initialize the interactive session.

A user login file commonly sources `~/.bashrc` to share interactive configuration between login and non-login shells.

Shell Config MUST NOT assume that this relationship already exists.

Any integration with a user login file MUST respect its existing contents and ownership.

### 5.3 Interactive non-login startup

The normal sequence is:

1. Bash starts.
2. Bash reads `~/.bashrc`, if available.
3. The configuration initializes interactive behavior.
4. Bash presents its command prompt.

Interactive configuration SHOULD be placed behind the native startup boundary that is appropriate for this execution context.

### 5.4 Non-interactive startup

Non-interactive Bash normally does not read `~/.bashrc`.

However, it may read the file specified by `BASH_ENV`.

Bash also has special startup behavior for certain remote-shell invocations.

Shell Config MUST NOT assume that every non-interactive Bash process skips all startup configuration.

The implementation MUST account for:

- `BASH_ENV`.
- Login invocation options.
- Remote-shell startup behavior.
- POSIX compatibility mode.
- Invocation as `sh`.

The default Shell Config behavior MUST avoid adding expensive interactive initialization to these execution paths.

### 5.5 Recommended Bash responsibilities

| Startup boundary | Shell Config responsibility |
| --- | --- |
| Login configuration | Login-specific environment behavior, where explicitly integrated |
| Interactive configuration | Functions, aliases, completion, prompt, and interactive integrations |
| Non-interactive configuration | Only explicitly required lightweight behavior |
| Logout configuration | No default responsibility |

Bash startup implementation MUST preserve existing user login configuration and avoid assuming ownership of system-wide startup files.

Reference: [GNU Bash Reference Manual — Startup Files](https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html)

## 6. Zsh Startup Lifecycle

Zsh has a distinct startup sequence with separate files for environment, login, interactive, and login-completion initialization.

### 6.1 Native startup files

| File | Responsibility |
| --- | --- |
| `/etc/zshenv` | System-wide environment initialization |
| `$ZDOTDIR/.zshenv` | User environment initialization |
| `/etc/zprofile` | System-wide login initialization |
| `$ZDOTDIR/.zprofile` | User login initialization |
| `/etc/zshrc` | System-wide interactive initialization |
| `$ZDOTDIR/.zshrc` | User interactive initialization |
| `/etc/zlogin` | System-wide post-interactive login initialization |
| `$ZDOTDIR/.zlogin` | User post-interactive login initialization |
| `$ZDOTDIR/.zlogout` | User login-shell logout initialization |
| `/etc/zlogout` | System-wide login-shell logout initialization |

`$ZDOTDIR` determines the directory used for user Zsh startup files. If it is not configured, Zsh normally uses the user's home directory.

### 6.2 Startup sequence

Zsh processes the applicable startup files in this order:

1. `/etc/zshenv`
2. `$ZDOTDIR/.zshenv`
3. `/etc/zprofile`, for login shells
4. `$ZDOTDIR/.zprofile`, for login shells
5. `/etc/zshrc`, for interactive shells
6. `$ZDOTDIR/.zshrc`, for interactive shells
7. `/etc/zlogin`, for login shells
8. `$ZDOTDIR/.zlogin`, for login shells

The logout files are processed when a login shell exits.

### 6.3 Environment initialization

`.zshenv` is processed for normal Zsh invocations, including non-interactive shells.

It MUST remain lightweight.

Shell Config MUST NOT place prompt initialization, interactive key bindings, or expensive external integrations in `.zshenv`.

Only essential environment configuration should be considered for this startup boundary.

### 6.4 Login initialization

`.zprofile` is the appropriate user-level boundary for login-specific configuration.

Shell Config MAY use this boundary for explicitly approved login environment behavior.

It MUST NOT assume that `.zprofile` runs for every Zsh session.

### 6.5 Interactive initialization

`.zshrc` is the appropriate user-level boundary for interactive configuration.

It MAY initialize:

- Completion systems.
- Interactive key bindings.
- Prompt integrations.
- Navigation helpers.
- Interactive search integrations.
- User-facing functions and aliases.

### 6.6 Post-login initialization

`.zlogin` runs after the interactive startup file in login shells.

It MUST NOT be treated as a replacement for `.zshrc`.

Shell Config SHOULD avoid using `.zlogin` for normal interactive features.

### 6.7 Recommended Zsh responsibilities

| Startup boundary | Shell Config responsibility |
| --- | --- |
| `.zshenv` | Minimal environment configuration |
| `.zprofile` | Login-specific environment behavior |
| `.zshrc` | Interactive shell configuration |
| `.zlogin` | No default responsibility |
| `.zlogout` | No default responsibility |

The `RCS` and `GLOBAL_RCS` options can affect startup file processing. Shell Config MUST NOT modify these options without a documented requirement.

Reference: [Zsh Manual — Startup/Shutdown Files](https://zsh.sourceforge.io/Doc/Release/Files.html)

## 7. Fish Startup Lifecycle

Fish uses a different configuration model from Bash and Zsh.

Its configuration files are processed on every shell startup, regardless of whether the shell is interactive or a login shell.

### 7.1 Native startup locations

| Location | Responsibility |
| --- | --- |
| System configuration directory | System-wide configuration |
| Vendor configuration directory | Application and package-manager integrations |
| `~/.config/fish/conf.d/` | User configuration snippets |
| `~/.config/fish/config.fish` | Main user configuration |
| `~/.config/fish/functions/` | Autoloadable user functions |

The configuration directory can be affected by `XDG_CONFIG_HOME`.

The exact system and vendor configuration locations can vary by platform and installation.

### 7.2 Startup sequence

Fish processes applicable configuration snippets before the main user configuration file.

The general sequence includes:

1. System configuration.
2. Vendor configuration snippets.
3. User configuration snippets in `conf.d/`.
4. User `config.fish`.
5. Function autoloading when functions are invoked.

Configuration snippets are processed in filename order within their respective directories.

The main user configuration file is processed after the snippets, allowing user configuration to override earlier settings.

### 7.3 Interactive initialization

Fish provides native context checks:

```fish
status --is-interactive
status --is-login
```

Interactive-only configuration MUST use the appropriate check.

Examples include:

- Prompt initialization.
- Interactive key bindings.
- Command-line widgets.
- Interactive search integrations.

### 7.4 Login initialization

Login-specific configuration MUST use `status --is-login`.

Shell Config MUST NOT assume that every Fish shell is a login shell.

### 7.5 Non-interactive initialization

Because Fish processes configuration files in non-interactive contexts, configuration MUST explicitly separate interactive behavior.

Non-interactive initialization MUST avoid:

- Prompt rendering.
- Interactive key bindings.
- Terminal-dependent commands.
- Unnecessary output.
- Expensive interactive integrations.

### 7.6 Function autoloading

Fish supports function autoloading from configured function directories.

Shell Config SHOULD use native function autoloading where it improves startup performance and module organization.

It MUST avoid loading every optional function eagerly when native autoloading provides a more efficient approach.

### 7.7 Recommended Fish responsibilities

| Startup boundary | Shell Config responsibility |
| --- | --- |
| System and vendor configuration | No ownership by default |
| `conf.d/` | Small, clearly scoped startup snippets where explicitly deployed |
| `config.fish` | Main user configuration integration |
| `functions/` | Autoloadable shell functions |
| Interactive context | Prompt, key bindings, and interactive integrations |
| Login context | Explicit login-specific behavior |

Shell Config MUST NOT assume ownership of system-wide Fish configuration or vendor directories.

Reference: [Fish Documentation — Configuration Files](https://fishshell.com/docs/current/language.html#configuration)

## 8. PowerShell 7+ Startup Lifecycle

PowerShell uses profile scripts to initialize user and host-specific environments.

PowerShell Profile management belongs to the dedicated `powershell-profile` repository.

Shell Config MUST respect that ownership boundary.

### 8.1 Native profile locations

PowerShell supports four standard profile scopes.

| Profile | Scope |
| --- | --- |
| `$PROFILE.AllUsersAllHosts` | All users and all hosts |
| `$PROFILE.AllUsersCurrentHost` | All users and current host |
| `$PROFILE.CurrentUserAllHosts` | Current user and all hosts |
| `$PROFILE.CurrentUserCurrentHost` | Current user and current host |

The actual paths depend on the operating system and PowerShell installation.

Host applications may also provide additional host-specific profiles.

The `$PROFILE` automatic variable exposes the profile paths for the current session.

### 8.2 Startup sequence

PowerShell executes applicable profiles in this order:

1. All Users, All Hosts.
2. All Users, Current Host.
3. Current User, All Hosts.
4. Current User, Current Host.

The final profile provides the last opportunity to apply session-specific settings.

### 8.3 Profile ownership

The `powershell-profile` repository owns dedicated profile management.

Shell Config MUST NOT:

- Replace PowerShell profile files.
- Create competing profile entry points.
- Manage profile installation or deployment.
- Override profile ownership.
- Introduce undocumented profile loading behavior.

Any integration MUST follow an explicitly documented contract between the two repositories.

### 8.4 Interactive and non-interactive execution

PowerShell profiles are normally processed during session startup unless profile loading is disabled.

The `-NoProfile` parameter prevents profile execution.

The `-NonInteractive` parameter changes how PowerShell handles interactive prompts. It does not, by itself, establish a universal guarantee that profile scripts will not run.

Therefore, profile code MUST NOT assume that every PowerShell process provides an interactive terminal.

Interactive features MUST use explicit, tested execution-context checks appropriate to the supported PowerShell hosts.

These checks must account for:

- Host capabilities.
- Availability of interactive input and output.
- Invocation mode.
- Remote execution.
- Automation requirements.

### 8.5 Remote sessions

Remote PowerShell sessions require additional care.

Profile behavior can differ depending on how the remote session is created and which host or remoting mechanism is used.

Configuration MUST NOT assume that a local interactive profile is available or appropriate in every remote session.

### 8.6 Execution policy

PowerShell execution policy can affect whether profile scripts execute.

Shell Config MUST NOT silently change the user's execution policy during startup.

Execution policy configuration and profile deployment MUST remain separate responsibilities.

### 8.7 Recommended PowerShell responsibilities

| Startup boundary | Shell Config responsibility |
| --- | --- |
| All Users profiles | No ownership |
| Current User profiles | No ownership of profile lifecycle |
| Host-specific profiles | No ownership |
| Session-level shell behavior | Integration through an approved contract |
| Interactive features | Conditional initialization through the approved PowerShell integration |
| Non-interactive execution | Avoid terminal-dependent behavior |

Reference: [Microsoft Learn — about_Profiles](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)

## 9. Nushell Startup Lifecycle

Nushell uses dedicated environment, configuration, and login files.

It also supports vendor and user autoload directories.

### 9.1 Native startup files

| File or location | Responsibility |
| --- | --- |
| `env.nu` | Environment initialization |
| `config.nu` | General shell configuration |
| `login.nu` | Login-specific initialization |
| Vendor autoload directories | Application and package-manager configuration |
| User autoload directory | User configuration snippets |

The default configuration directory is platform-dependent and can be influenced by environment variables and command-line options.

Nushell exposes configuration paths through its `$nu` record.

### 9.2 Startup sequence

The general configuration sequence is:

1. Initialize Nushell defaults and runtime state.
2. Load the internal default environment configuration.
3. Load the user's `env.nu`.
4. Load the internal default configuration.
5. Load the user's `config.nu`.
6. Load `login.nu` when running as a login shell.
7. Load vendor autoload files.
8. Load user autoload files.
9. Initialize the interactive command-line environment when applicable.

The exact runtime sequence depends on the invocation mode and command-line options.

### 9.3 Environment initialization

`env.nu` is the native environment initialization file.

It MUST be treated as an early startup boundary.

Environment configuration SHOULD remain focused on values required by the Nushell session.

Shell Config MUST avoid placing prompt rendering and unnecessary interactive integrations in this stage.

### 9.4 General configuration

`config.nu` is the main configuration entry point.

It MAY:

- Configure `$env.config`.
- Define custom commands.
- Import modules.
- Configure interactive behavior conditionally.
- Initialize supported shell integrations.

The implementation MUST distinguish general configuration from behavior that requires an interactive command-line session.

### 9.5 Login initialization

`login.nu` runs for login shells.

Shell Config MAY use it for explicitly approved login-specific behavior.

It MUST NOT assume that every Nushell process runs as a login shell.

### 9.6 Autoload directories

Nushell supports vendor and user autoload directories.

These directories provide a native mechanism for loading modular configuration files.

Shell Config SHOULD use native autoloading when appropriate.

It MUST account for file ordering and avoid ambiguous module dependencies.

### 9.7 Command-line invocation modes

Nushell provides different invocation options, including:

- `--login`
- `--interactive`
- `--commands`
- `--execute`
- Script-file execution

These options affect startup and configuration processing.

In particular, command execution and script-file invocation do not necessarily load configuration files in the same way as an ordinary interactive session.

Shell Config MUST test the supported invocation modes explicitly.

### 9.8 Recommended Nushell responsibilities

| Startup boundary | Shell Config responsibility |
| --- | --- |
| `env.nu` | Essential environment initialization |
| `config.nu` | General configuration and conditional module loading |
| `login.nu` | Explicit login-specific behavior |
| Vendor autoload | No ownership by default |
| User autoload | Modular configuration where explicitly deployed |
| Interactive command line | Prompt and interactive enhancements |

Reference: [Nushell Documentation — Configuration](https://www.nushell.sh/book/configuration.html)

## 10. Cross-Shell Startup Comparison

The following table summarizes the main startup boundaries.

| Shell | Environment boundary | Interactive boundary | Login boundary |
| --- | --- | --- | --- |
| Bash | Login files or explicitly selected environment initialization | `~/.bashrc` | `~/.bash_profile`, `~/.bash_login`, or `~/.profile` |
| Zsh | `.zshenv` | `.zshrc` | `.zprofile` and `.zlogin` |
| Fish | `conf.d/` and `config.fish`, with context checks | `status --is-interactive` | `status --is-login` |
| PowerShell | Approved profile integration | Explicit host and execution-context checks | No separate standard login profile |
| Nushell | `env.nu` | Conditional logic in `config.nu` and autoloaded modules | `login.nu` |

These files do not provide identical execution semantics.

Shell Config MUST implement each boundary according to its native runtime.

## 11. Environment Initialization

Environment initialization MUST be separated from interactive configuration.

### 11.1 Environment variables

Environment initialization MAY configure:

- User-level executable paths.
- Application environment variables.
- Shell-specific environment settings.
- Platform-specific session values.
- Development environment variables explicitly assigned to Shell Config.

The implementation MUST:

- Preserve existing user values unless an explicit override policy exists.
- Avoid exposing secrets.
- Use platform-appropriate path handling.
- Avoid persistent system modifications.
- Avoid assuming that a particular package manager installed an application.

### 11.2 PATH initialization

`PATH` configuration MUST be deterministic and idempotent.

The implementation SHOULD:

- Preserve existing entries.
- Avoid duplicate entries.
- Check directories when appropriate.
- Use native path manipulation mechanisms.
- Avoid hardcoded machine-specific locations.
- Respect the platform's path conventions.

`PATH` initialization MUST NOT perform package discovery or installation.

### 11.3 Parent process environment

Environment variables inherited from the parent process MUST be treated as existing user or system state.

Shell Config MUST NOT overwrite inherited values without a documented reason.

### 11.4 Environment ownership

Shell Config may initialize the current shell session.

It MUST NOT become the source of truth for application configuration or system-wide environment management owned by other HETFS repositories.

## 12. Interactive Initialization

Interactive initialization MUST occur only when the shell supports the required behavior.

### 12.1 Prompt

Prompt initialization MUST be isolated from core environment setup.

It SHOULD:

- Detect available prompt providers.
- Avoid competing prompt implementations.
- Preserve a usable fallback.
- Avoid expensive startup operations.
- Respect existing prompt ownership.

### 12.2 Completion

Completion initialization MUST use native shell completion mechanisms.

It SHOULD be conditional on the required application or completion provider.

A missing optional provider MUST NOT break shell startup.

### 12.3 Key bindings

Interactive key bindings MUST only be configured when the shell provides the required interactive input facilities.

They MUST NOT interfere with non-interactive command execution.

### 12.4 Interactive applications

Applications that require terminal input or interactive rendering MUST be initialized only in suitable interactive contexts.

Examples include interactive search, navigation, and terminal-based development tools.

## 13. Startup Safety Requirements

Startup is a critical execution boundary.

The following requirements are mandatory.

### 13.1 No installation

Shell startup MUST NOT:

- Install packages.
- Update packages.
- Download dependencies.
- Clone repositories.
- Invoke package managers to resolve missing tools.
- Automatically install shell plugins.

Dependency installation belongs to the appropriate provisioning or deployment workflow.

### 13.2 No destructive operations

Startup MUST NOT:

- Delete user files.
- Overwrite unrelated configuration.
- Reset application settings.
- Modify system-wide configuration.
- Change file ownership or permissions without an approved requirement.

### 13.3 No network dependency

Normal shell startup MUST NOT require network access.

Optional integrations MUST continue safely when network connectivity is unavailable.

### 13.4 No administrative requirements

Shell initialization MUST NOT require administrator or root privileges.

A normal user session MUST be sufficient for supported configuration behavior.

### 13.5 No unexpected output

Non-interactive initialization MUST avoid unexpected output.

This includes:

- Welcome messages.
- Status banners.
- Debug messages.
- Tool initialization output.
- Prompt-related output.

Diagnostics MUST be controlled and directed appropriately.

### 13.6 No hidden persistent state

Startup MUST NOT create or modify persistent files merely because a shell session begins.

Any persistent configuration operation MUST belong to an explicit deployment or configuration-management workflow.

### 13.7 Failure isolation

Missing optional tools or failed optional integrations MUST NOT prevent unrelated shell functionality from loading.

Critical initialization failures MUST remain distinguishable from optional integration failures.

### 13.8 Respect startup bypass mechanisms

Shell Config MUST preserve native mechanisms for bypassing or controlling startup configuration.

Examples include:

- Bash `--noprofile` and `--norc`.
- Zsh startup options.
- PowerShell `-NoProfile`.
- Nushell configuration-related command-line options.

Testing MUST verify that supported bypass mechanisms behave as expected.

## 14. Startup Performance

Startup performance MUST be measured rather than assumed.

### 14.1 Performance requirements

Implementations SHOULD:

- Minimize external process creation.
- Avoid unnecessary command substitutions.
- Avoid repeated executable discovery.
- Avoid recursive directory scans.
- Avoid network requests.
- Load optional features conditionally.
- Use native autoloading where beneficial.
- Defer nonessential work where supported.

### 14.2 Performance measurement

Each shell MUST be benchmarked independently.

Measurements SHOULD include:

- Baseline startup without Shell Config.
- Startup with core configuration.
- Startup with interactive integrations.
- Startup in non-interactive execution.
- Startup with optional tools unavailable.

The test environment MUST be documented.

### 14.3 Performance targets

Measurable startup targets SHOULD be established after baseline measurements.

This document does not assign unverified startup-time limits.

## 15. Startup Diagnostics

Shell Config SHOULD provide a controlled way to inspect startup state.

Diagnostics MAY report:

- Detected shell.
- Shell version.
- Operating system.
- Execution context.
- Configuration availability.
- Loaded modules.
- Missing optional integrations.
- Initialization errors.

Diagnostics MUST NOT run automatically in every non-interactive session.

A diagnostic command SHOULD be available for troubleshooting without requiring a complete shell restart.

The final command name and output format remain implementation decisions.

## 16. Testing Requirements

Startup behavior MUST be tested independently for every supported shell.

### 16.1 Context validation

Tests SHOULD cover:

| Context | Required validation |
| --- | --- |
| Interactive login | Environment and interactive configuration |
| Interactive non-login | Interactive configuration without login assumptions |
| Non-interactive login | Login behavior without interactive features |
| Non-interactive non-login | Minimal startup and script compatibility |
| Remote execution | Appropriate remote-session behavior |
| Startup bypass | Native startup suppression behavior |

Not every shell exposes all these contexts through identical mechanisms. Tests MUST reflect the shell's native behavior.

### 16.2 Bash validation

Tests SHOULD cover:

- Login startup.
- Interactive non-login startup.
- Non-interactive execution.
- `BASH_ENV`.
- Remote-shell startup behavior.
- `--noprofile`.
- `--norc`.
- POSIX mode where applicable.

### 16.3 Zsh validation

Tests SHOULD cover:

- `.zshenv` execution.
- Login initialization.
- Interactive initialization.
- Non-interactive execution.
- `$ZDOTDIR`.
- `RCS` and `GLOBAL_RCS` behavior.
- Startup option handling.

### 16.4 Fish validation

Tests SHOULD cover:

- Configuration snippet ordering.
- `config.fish` execution.
- Interactive and non-interactive behavior.
- Login and non-login behavior.
- Function autoloading.
- Missing optional integrations.

### 16.5 PowerShell validation

Tests SHOULD cover:

- PowerShell 7+ compatibility.
- Profile execution order.
- `-NoProfile`.
- `-NonInteractive`.
- Host-specific profile behavior.
- Remote-session behavior.
- Execution policy restrictions.

Tests MUST preserve the ownership boundary with `powershell-profile`.

### 16.6 Nushell validation

Tests SHOULD cover:

- `env.nu`.
- `config.nu`.
- `login.nu`.
- Vendor and user autoload behavior.
- Login and interactive options.
- Command execution with `-c`.
- Script-file execution.
- Configuration override options.

### 16.7 Regression testing

Changes to startup behavior MUST include appropriate regression tests.

A change MUST NOT introduce:

- Interactive output into scripts.
- Duplicate initialization.
- Unnecessary external process creation.
- Broken login behavior.
- Missing environment variables.
- Startup failures when optional tools are unavailable.

## 17. Cross-Repository Integration

Startup integration MUST respect the repository ownership model.

### 17.1 PowerShell Profile

`powershell-profile` owns dedicated PowerShell profile implementation and management.

Shell Config MUST use the documented integration contract.

It MUST NOT create or replace PowerShell profile entry points independently.

### 17.2 Archdotfiles

Archdotfiles owns user-level dotfiles and chezmoi deployment.

Shell Config MUST NOT introduce a competing deployment mechanism for user configuration.

The startup integration MUST document which configuration assets are deployed and which implementation owns them.

### 17.3 Arch-Hyprland

Arch-Hyprland owns system installation, package management, and deployment integration.

Shell Config MUST NOT depend on Arch-Hyprland to initialize a shell.

A supported shell configuration MUST remain usable outside an Arch-Hyprland installation.

### 17.4 Neovim Config

Neovim Config owns editor runtime configuration.

Shell Config may provide shell-level editor integration but MUST NOT initialize or manage Neovim's internal configuration.

### 17.5 Terminal emulator independence

Shell startup MUST NOT require WezTerm or another specific terminal emulator.

Terminal capability detection MAY be used when necessary, but terminal emulator configuration remains outside Shell Config.

## 18. Operational Requirements

The startup implementation MUST provide predictable behavior across supported environments.

### 18.1 Platform compatibility

Platform detection MUST use native shell capabilities and environment information.

The implementation MUST NOT assume that:

- All Linux environments use the same startup conventions.
- All Windows environments use PowerShell.
- WSL behaves identically to native Linux.
- MSYS2 and Git Bash provide identical runtime behavior.
- macOS uses the same configuration paths as Linux.

### 18.2 Configuration location

Configuration locations MUST be resolved using native shell mechanisms and platform conventions.

Machine-specific paths MUST NOT be hardcoded.

### 18.3 User configuration preservation

The startup implementation MUST preserve existing user-owned configuration.

Any deployment or integration mechanism MUST document how existing files are handled.

### 18.4 Recovery

A startup failure MUST NOT leave the user's shell in an unrecoverable state.

The implementation SHOULD provide a documented recovery path using native startup bypass options.

## 19. Architectural Constraints

The following requirements are mandatory:

1. All five officially supported shells retain their native startup mechanisms.
2. Login and interactive contexts MUST be handled independently where the shell supports them.
3. Environment initialization MUST remain separate from interactive initialization.
4. Non-interactive execution MUST avoid unnecessary interactive behavior.
5. Shell startup MUST NOT install, update, or download software.
6. Startup MUST NOT require network access or administrative privileges.
7. `PATH` initialization MUST be idempotent.
8. Optional integrations MUST fail safely.
9. Startup MUST avoid unexpected output in non-interactive execution.
10. Native startup bypass mechanisms MUST be preserved.
11. PowerShell profile management MUST remain within `powershell-profile`.
12. User-level configuration deployment MUST remain within Archdotfiles.
13. System provisioning MUST remain within Arch-Hyprland.
14. Neovim configuration MUST remain within Neovim Config.
15. Terminal emulator configuration MUST remain outside Shell Config.

## 20. Decisions Required Before Implementation

The following decisions remain open:

- Exact startup entry points for each shell.
- Whether Shell Config uses native snippets, explicit imports, or both.
- How configuration assets are integrated with Archdotfiles.
- The PowerShell integration mechanism.
- Module loading behavior for each execution context.
- Startup diagnostics and logging conventions.
- Startup performance targets.
- Minimum supported shell versions.
- Platform-specific startup compatibility requirements.
- Recovery and troubleshooting command conventions.

These decisions MUST be documented before implementation.

## 21. Acceptance Criteria

This document is ready for implementation when:

- Native startup files are identified for all five shells.
- Login and interactive execution contexts are documented.
- Non-interactive behavior is explicitly defined.
- Environment and interactive initialization are separated.
- Shell-specific loading order is documented.
- Optional integration behavior is defined.
- Startup safety requirements are enforceable.
- Native startup bypass mechanisms are preserved.
- Startup performance can be measured.
- Context-specific tests are defined.
- Cross-repository ownership boundaries are respected.
- Remaining implementation decisions are resolved or tracked.

## 22. References

The following official documentation defines the native startup behavior used by this architecture.

- [GNU Bash Reference Manual — Startup Files](https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html)
- [Zsh Documentation — Startup and Shutdown Files](https://zsh.sourceforge.io/Doc/Release/Files.html)
- [Fish Documentation — Configuration Files](https://fishshell.com/docs/current/language.html#configuration)
- [Microsoft Learn — about_Profiles](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)
- [Nushell Documentation — Configuration](https://www.nushell.sh/book/configuration.html)

---

<div align="center">

HETFS LTD. — Code for a Brighter Future

</div>
