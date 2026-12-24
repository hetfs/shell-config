Repository Boundaries

Clear ownership. Native implementations. Independent responsibilities.

Field| Value
Project| HETFS Shell Config
Status| Proposed
Version| 1.3
Last updated| 2026-12-24

---

Table of Contents

1. "Purpose" (#1-purpose)
2. "Boundary Principles" (#2-boundary-principles)
3. "Official Project Scope" (#3-official-project-scope)
4. "Ownership Model" (#4-ownership-model)
5. "Project Responsibilities" (#5-project-responsibilities)
6. "Out-of-Scope Responsibilities" (#6-out-of-scope-responsibilities)
7. "Repository Organization" (#7-repository-organization)
8. "Internal Component Boundaries" (#8-internal-component-boundaries)
9. "Shell Isolation and Shared Conventions" (#9-shell-isolation-and-shared-conventions)
10. "External Integration Boundaries" (#10-external-integration-boundaries)
11. "Dependency Direction" (#11-dependency-direction)
12. "Configuration Loading and Deployment" (#12-configuration-loading-and-deployment)
13. "Cross-Project Boundaries" (#13-cross-project-boundaries)
14. "Change Management" (#14-change-management)
15. "Conflict Resolution" (#15-conflict-resolution)
16. "Security and Reliability" (#16-security-and-reliability)
17. "Testing and Validation Responsibilities" (#17-testing-and-validation-responsibilities)
18. "Architectural Constraints" (#18-architectural-constraints)
19. "Decisions Requiring Explicit Approval" (#19-decisions-requiring-explicit-approval)
20. "Acceptance Criteria" (#20-acceptance-criteria)
21. "Related Documents" (#21-related-documents)

---

1. Purpose

This document defines what HETFS Shell Config owns, where its boundaries lie, and how it integrates with users, external tools, platforms, and related projects.

Its purpose is to prevent duplicated responsibilities, conflicting configuration ownership, hidden dependencies, and unintended changes to user or application state.

This document establishes architectural policy. It does not imply that every described component, integration, or deployment mechanism is implemented.

2. Boundary Principles

Principle| Requirement
Single responsibility| Each component has a defined purpose and avoids unrelated functionality.
Native| Each shell uses its own language, conventions, startup behavior, and execution model.
Explicit ownership| Every managed asset has a defined owner. No component silently takes ownership of another component's resources.
Explicit integration| Prerequisites, initialization, ownership, and failure handling are documented.
Independent| Each shell can be understood, modified, and tested independently.
Minimal dependencies| Native capabilities are preferred. External tools remain optional unless explicitly approved as mandatory dependencies.
Safe boundaries| Components introduce no undocumented side effects on other components, projects, applications, or user files.
Reversible changes| Changes to managed assets have documented conflict handling and recovery behavior.

3. Official Project Scope

HETFS Shell Config officially supports five shells:

Shell| Project responsibility
"Bash" (https://www.gnu.org/software/bash/)| Native shell configuration
"Zsh" (https://www.zsh.org/)| Native shell configuration
"Fish" (https://fishshell.com/)| Native shell configuration
"PowerShell 7+" (https://github.com/PowerShell/PowerShell)| Explicitly approved shell-side integration
"Nushell" (https://www.nushell.sh/)| Native shell configuration

PowerShell 7.0 or newer is in scope. Windows PowerShell 5.1 is excluded.

PowerShell profile lifecycle, profile configuration, and profile deployment belong to "HETFS PowerShell Profile" (https://github.com/hetfs/powershell-profile). Shell Config MUST NOT duplicate those responsibilities.

The "powershell/" directory is limited to explicitly approved shell-side integration responsibilities. Its existence does not transfer ownership of PowerShell profiles to this repository.

Adding or removing a supported shell requires an explicit architectural decision. Platform compatibility is classified and validated separately for each shell and execution environment.

4. Ownership Model

Ownership follows responsibility, not whether Shell Config reads, detects, or interacts with an asset.

Category| Examples| Ownership rule
Shell Config-owned| Shell modules, aliases, functions, completion, prompt initialization, key bindings, diagnostics, tests, documentation| Maintained in this repository
User-owned| Personal aliases, functions, overrides, unmanaged startup files, preferences| Preserved unless the user explicitly configures an approved override mechanism
External tool-owned| fzf, Starship, Git, eza, Neovim, terminal configuration, application plugins| Integrated without taking ownership
Platform-owned| Operating system settings, system paths, package managers, services, system startup files| Detected and adapted to, not managed

For every user-owned file loaded by Shell Config, the implementation MUST document:

- Its location and discovery mechanism.
- When it is loaded.
- Whether it is optional or required.
- Its position relative to project configuration.
- Its failure behavior.
- How conflicts with project definitions are resolved.

Reading or sourcing a user file does not make that file project-owned.

5. Project Responsibilities

5.1 Native shell configuration

Shell Config owns shell-side behavior implemented through native mechanisms, including:

- Interactive initialization.
- Session environment and "PATH" configuration.
- Aliases, functions, and abbreviations.
- Completion and command discovery.
- Prompt initialization and integration.
- Key bindings and shell-specific behavior.
- Diagnostics and startup controls.

Each implementation MUST follow its shell's native execution model.

5.2 Platform and capability detection

Shell Config MAY detect:

- Operating system and shell version.
- Execution environment and compatibility layer.
- Available executables and capabilities.
- User configuration locations.
- Optional integrations and their prerequisites.

Native Windows, WSL, MSYS2, and Git Bash MUST be distinguished where their behavior differs.

Detection MUST NOT perform provisioning or modify system state.

5.3 Module initialization

Shell Config owns:

- Module boundaries and responsibilities.
- Prerequisite checks.
- Loading order and initialization behavior.
- Duplicate initialization prevention.
- Required and optional module handling.
- Startup diagnostics and failure isolation.

Missing optional components MUST NOT prevent unrelated configuration from loading.

5.4 Environment management

Shell Config owns approved shell-session environment configuration, including:

- Documented environment defaults.
- Session-level "PATH" entries.
- Preservation of inherited values.
- Shell-specific environment behavior.
- Validation of configured values.

It does not own system-wide environment provisioning or persistent operating system configuration.

5.5 External tool integration

Shell Config owns only the shell-side integration of optional external tools.

Examples include:

- "bat"
- "direnv"
- "eza"
- "fd"
- "fzf"
- "ripgrep"
- "starship"
- "yazi"
- "zoxide"

These are examples, not mandatory dependencies.

Shell Config MAY:

- Detect available executables.
- Initialize supported shell integrations.
- Define related shell aliases and functions.
- Configure documented session-level variables.
- Check compatibility and report unavailable features.

Shell Config MUST NOT:

- Install, update, remove, or package external tools.
- Assume a package manager or installation method.
- Take ownership of an application's native configuration.
- Modify external application settings without an explicit architectural decision.

A missing optional tool MUST NOT block shell startup.

5.6 Validation

Shell Config owns validation of its own behavior, including:

- Syntax and parser checks.
- Configuration contracts.
- Module loading and failure handling.
- Startup regression tests.
- Environment and ownership behavior.
- Platform compatibility.
- Optional integration behavior.
- Deployment safety where deployment is implemented.
- Documentation consistency.

Every supported shell requires appropriate native validation.

6. Out-of-Scope Responsibilities

Area| Not owned by Shell Config
Operating system| Installation, upgrades, provisioning, packages, services, and system-wide environment
Tool lifecycle| Installing, updating, removing, versioning, or repairing tools and repositories
Application configuration| Editor, terminal, theme, application plugin, setting, and application data management
General provisioning| Development environment provisioning beyond shell-session configuration
User dotfiles| General dotfile deployment, synchronization, and chezmoi management
PowerShell profile lifecycle| Profile creation, deployment, updates, and configuration management

Shell commands MAY interact with applications without owning their configuration.

Where another project owns user-level deployment or application configuration, Shell Config MUST integrate through an explicit contract rather than duplicate that responsibility.

7. Repository Organization

7.1 Shell directories

Each shell implementation has an independent, identifiable boundary.

The preferred top-level structure is:

bash/
zsh/
fish/
powershell/
nushell/

Tests SHOULD mirror the shell directory structure:

tests/
├── bash/
├── zsh/
├── fish/
├── powershell/
└── nushell/

No shell implementation may depend on another shell's source files, syntax, runtime, or startup configuration.

7.2 Shared resources

The repository MAY share:

- Architecture and development documentation.
- Configuration contracts.
- Contract tests and validation tooling.
- CI workflows.
- Contribution guidelines.
- Repository metadata.

Shared resources establish conventions and validation requirements. They MUST NOT introduce cross-shell runtime dependencies or hidden configuration synchronization.

7.3 Structural changes

Repository layout changes MUST preserve clear ownership and independent shell implementations.

Any proposed shared implementation layer MUST be reviewed for:

- Runtime dependencies between shells.
- Duplicated or synchronized state.
- Hidden cross-shell behavior.
- Unnecessary abstraction.
- Loss of native shell behavior.
- Increased maintenance complexity.

A shared directory does not imply shared runtime behavior.

8. Internal Component Boundaries

Component| Owns| Does not own
Shell configuration| Native shell behavior| Other shells' internals
Environment management| Shell-session environment| System provisioning
Platform detection| OS, shell, runtime, and capabilities| Operating system provisioning
Module initialization| Loading, prerequisites, and failure handling| Software installation
Optional integrations| Shell-side initialization| Tool lifecycle and native application configuration
Functions and aliases| Project-provided commands| User-owned definitions
Prompt integration| Shell-side prompt initialization| Prompt application configuration
Validation| This repository's behavior| Unrelated applications
Documentation| Repository contracts and policies| Unapproved external project policies

Components communicate through documented interfaces. Implementation details remain private unless an explicit interface requires them to be exposed.

9. Shell Isolation and Shared Conventions

9.1 Isolation

Shell code MUST NOT be loaded by an incompatible shell.

Implementations MUST NOT assume another shell's:

- Syntax.
- Functions or aliases.
- Environment variables.
- Startup files.
- Completion framework.
- Prompt implementation.
- Runtime behavior.

9.2 Shared conventions

Naming, documentation, module organization, error reporting, compatibility requirements, validation, and ownership principles are shared across implementations.

Source code, loaders, and runtime behavior remain native to each shell.

9.3 Equivalent functionality

Equivalent features MUST respect native shell behavior.

Examples include:

- Fish's native completion and function model.
- Nushell's structured data and pipeline model.
- PowerShell's object pipeline and command model.
- Bash and Zsh's distinct startup and completion mechanisms.

Equivalent functionality does not require identical implementation or a shared abstraction.

9.4 Unavailable features

A feature unavailable in one shell MUST NOT cause its entire configuration to fail.

Unsupported behavior MUST be documented. Implementations MUST NOT introduce artificial compatibility layers solely to force feature parity.

10. External Integration Boundaries

10.1 Executables

Integrations MUST:

- Check executable availability before initialization.
- Avoid unnecessary hardcoded executable paths.
- Respect platform-specific command differences.
- Avoid package-manager assumptions.
- Document minimum versions and compatibility requirements where applicable.

10.2 Environment

Integrations MUST respect:

- Interactive and non-interactive execution.
- Login and non-login startup behavior.
- Platform-specific environment conventions.
- Existing user-defined values.
- Session boundaries.

An integration MUST NOT change unrelated or persistent system state.

10.3 Applications

Commands, aliases, functions, and initialization hooks MUST remain at the shell integration boundary.

Application installation, updates, plugins, themes, and native configuration remain owned by their respective applications or projects.

10.4 Failure handling

A missing or failing optional integration MUST NOT block unrelated configuration.

Failures SHOULD produce useful diagnostics without exposing sensitive information or disrupting the shell.

11. Dependency Direction

The following rules govern dependencies:

1. No shell implementation requires another shell's runtime.
2. Shared documentation and conventions do not create implementation dependencies.
3. External integrations remain optional unless explicitly approved as mandatory.
4. Platform detection does not require external applications.
5. Module initialization does not install or update software.
6. Components SHOULD be independently testable.
7. Modules MUST avoid circular dependencies.
8. Core behavior MUST NOT require application-owned or user-owned configuration unless the dependency is explicitly documented.
9. External project integrations MUST use documented contracts rather than undocumented implementation details.

12. Configuration Loading and Deployment

12.1 Shell startup

Each shell uses its native startup mechanisms.

Its documentation MUST identify:

- Startup entry points.
- Required and optional modules.
- Module loading order.
- Interactive and non-interactive behavior.
- Failure handling.
- User configuration and override behavior.

A module MUST NOT load another module merely to reuse undocumented side effects.

Shell startup MUST NOT install software, download files, clone repositories, or provision directories.

12.2 User configuration

For each supported user configuration extension point, the implementation MUST document:

- File location and discovery behavior.
- Loading order.
- Whether the file is optional or required.
- Error handling.
- Ownership and precedence rules.

Startup MUST NOT create, overwrite, or modify user-owned configuration files.

A shell implementation MUST NOT claim to support a local override mechanism until that mechanism exists and has been validated.

12.3 Setup and provisioning

Setup scripts are separate from shell startup.

A setup script MAY provision explicitly declared state directories or migrate configuration data when the operation is documented and safe.

It MUST:

- Operate only on declared destinations.
- Preserve existing user data.
- Avoid overwriting existing destinations without explicit authorization.
- Validate prerequisites and inputs.
- Report failures clearly.
- Support safe repeated execution where applicable.

12.4 Deployment

Deployment, where implemented, MUST remain separate from startup.

It manages only explicitly declared Shell Config-owned assets and MUST document:

- Managed files and directories.
- Destination paths.
- Ownership and conflict handling.
- Existing-file behavior.
- Recovery and rollback procedures.

Deployment MUST NOT silently overwrite user-owned or externally managed files.

See the "Configuration Contract" (./configuration-contract.md).

13. Cross-Project Boundaries

Related HETFS projects retain independent ownership of their respective responsibilities.

Project| Ownership boundary
"HETFS PowerShell Profile" (https://github.com/hetfs/powershell-profile)| PowerShell 7+ profile lifecycle, deployment, and configuration management
"HETFS Archdotfiles" (https://github.com/hetfs/archdotfiles)| User-level dotfiles, configuration templates, and chezmoi management
"HETFS Neovim Config" (https://github.com/hetfs/nvim-config)| Neovim configuration
"HETFS WezTerm Config" (https://github.com/hetfs/wezterm-config)| WezTerm configuration
"HETFS Arch-Hyprland" (https://github.com/hetfs/Arch-hyprland)| Arch Linux installation, system setup, and Hyprland integration

Shell Config MUST NOT duplicate another project's responsibilities or depend on another project's configuration for core shell startup.

Cross-project integration requires:

1. An identified ownership boundary.
2. An agreed integration contract.
3. Documented prerequisites and interfaces.
4. Defined failure behavior.
5. Validation that the integration does not violate either project's ownership.

An integration does not transfer ownership of the external project's assets to Shell Config.

14. Change Management

Changes affecting ownership, project scope, dependencies, startup behavior, or deployment MUST be reviewed before implementation.

A change proposal MUST identify:

- The affected component and owner.
- The reason for the change.
- Dependencies and integration effects.
- Compatibility implications.
- User-visible behavior changes.
- Migration requirements for breaking changes.
- Required tests and documentation updates.

Breaking changes MUST include documented migration steps.

15. Conflict Resolution

When ownership is unclear, the affected asset MUST remain unchanged until an explicit decision is recorded.

User-owned files MUST NOT be overwritten, deleted, or modified to resolve a conflict.

15.1 Definition precedence

HETFS Shell Config uses "HETFS_CONFIG_PRECEDENCE" to control conflicts between HETFS-provided aliases and functions and existing user definitions.

Value| Behavior
"user"| Default. Preserve existing user definitions when a conflict exists.
"hetfs"| Give HETFS definitions precedence over conflicting definitions.
Invalid or unset| Use "user" precedence; invalid values SHOULD produce a warning.

The setting MUST be implemented natively by each shell.

It MUST NOT introduce a shared alias registry, cross-shell synchronization layer, or shared runtime abstraction.

Existing external executables do not automatically prevent HETFS from defining a shell alias or function with the same name.

Where a local user configuration file is supported, its documented loading order determines whether user definitions can override HETFS definitions after initialization.

Each shell MUST document its actual implementation and limitations. The project MUST NOT claim cross-shell parity where a native override mechanism has not been implemented.

16. Security and Reliability

All components MUST respect the repository's "Security Policy" (../../SECURITY.md).

The following requirements apply:

- Shell startup requires no elevated privileges.
- Startup performs no network access.
- Startup installs and downloads nothing.
- External input MUST be validated before use.
- Untrusted input MUST NOT be evaluated as executable code.
- Optional failures MUST be isolated.
- User-owned data and configuration MUST be preserved.
- Diagnostics MUST NOT expose secrets or sensitive environment values.
- Setup and deployment operations MUST use explicit destinations and safe conflict handling.

Security and reliability requirements apply independently to every supported shell.

17. Testing and Validation Responsibilities

Each shell MUST be validated in its native runtime and against its declared minimum version.

Boundary tests SHOULD verify:

- User-owned files remain unchanged.
- Existing definitions follow the configured precedence.
- Missing optional tools are tolerated.
- Optional module failures do not block unrelated initialization.
- Non-interactive startup remains safe.
- No shell loads another shell's source code.
- Startup performs no provisioning or network access.
- Setup scripts preserve existing user data.
- Deployment does not silently overwrite unmanaged files.

Compatibility claims MUST be backed by recorded evidence.

Test records SHOULD include:

- Shell and version.
- Operating system and execution environment.
- Test command.
- Exit status.
- Test summary.
- Skipped tests and unavailable dependencies.
- Validation date.

The presence of a test script does not establish that its tests pass.

18. Architectural Constraints

The following constraints are mandatory:

1. Shell implementations remain native and independent.
2. Every managed asset has an explicit owner.
3. User-owned configuration is preserved by default.
4. Shell startup performs no installation, download, or provisioning.
5. External tools remain optional unless explicitly approved otherwise.
6. Setup and deployment remain separate from startup.
7. Cross-project integrations use documented contracts.
8. Shared conventions MUST NOT become shared runtime dependencies.
9. Configuration precedence MUST be explicit and implemented natively.
10. Compatibility claims require validation evidence.

19. Decisions Requiring Explicit Approval

The following changes require an explicit architectural decision:

- Adding or removing a supported shell.
- Changing project or asset ownership.
- Introducing a mandatory external dependency.
- Introducing a shared runtime, generator, or synchronization layer.
- Introducing or changing deployment responsibilities.
- Changing the configuration precedence contract.
- Establishing a cross-repository integration contract.
- Changing startup behavior in a way that affects existing user configuration.
- Expanding the project's responsibility into system or application provisioning.

20. Acceptance Criteria

- [ ] Project scope and ownership categories are agreed.
- [ ] PowerShell profile ownership remains with HETFS PowerShell Profile.
- [ ] Archdotfiles retains ownership of user-level dotfiles and chezmoi management.
- [ ] Shell isolation and dependency rules are enforceable.
- [ ] Startup, setup, and deployment responsibilities are separated.
- [ ] User configuration and precedence behavior are documented per shell.
- [ ] External integrations have explicit prerequisites and failure behavior.
- [ ] Cross-project integrations use documented contracts.
- [ ] Related architecture documents agree with this boundary.
- [ ] Tests validate ownership, isolation, and startup safety.

21. Related Documents

- "Configuration Contract" (./configuration-contract.md)
- "System Architecture" (./architecture.md)
- "Architecture Overview" (./overview.md)
- "Module Design" (./module-design.md)
- "Startup Lifecycle" (./startup-lifecycle.md)
- "Environment Management" (./environment-management.md)
- "External Tool Integration" (./external-tool-integration.md)
- "Shell and Platform Support" (./shell-and-platform.md)
- "Feature Parity" (../PARITY.md)
- "Contributing" (../../CONTRIBUTING.md)

---

HETFS LTD. Code for a Brighter Future.
