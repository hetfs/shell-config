Repository Boundaries

Project: HETFS Shell Config
Document: Repository Boundaries
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

---

1. Purpose

This document defines the internal responsibility and ownership boundaries of HETFS Shell Config.

Its purpose is to:

- Establish the responsibilities owned by this repository.
- Define the boundaries between shell configuration components.
- Prevent duplicated or conflicting configuration responsibilities.
- Separate shell configuration from external-tool management.
- Establish clear rules for configuration loading and deployment.
- Define which functionality belongs inside or outside the project.
- Provide consistent boundaries for implementation, testing, and maintenance.

HETFS Shell Config focuses exclusively on native configuration and shell-specific functionality for its five officially supported shells.

2. Boundary Principles

All components within this repository MUST follow these principles.

2.1 Single responsibility

Every configuration component MUST have one clearly defined responsibility.

Components MUST NOT accumulate unrelated functionality or introduce dependencies that are unnecessary for their purpose.

2.2 Shell-native implementation

Each supported shell MUST retain its native configuration language, conventions, startup behavior, and execution model.

Shared architectural principles MUST NOT force different shells into an identical implementation.

2.3 Explicit ownership

Every configuration file, module, function, and integration MUST have an identifiable responsibility.

Components MUST NOT maintain competing implementations of the same functionality.

2.4 Explicit integration

Integrations with external tools MUST be intentional and documented.

The project MUST NOT assume undocumented executable paths, environment variables, configuration locations, or installation methods.

2.5 Independent evolution

Shell-specific components SHOULD remain independently understandable, maintainable, and testable.

Changes to one shell MUST NOT unnecessarily affect the configuration of another shell.

2.6 Minimal dependencies

The project SHOULD rely on native shell capabilities wherever practical.

External dependencies MUST be optional unless an explicit architectural decision establishes otherwise.

3. Official Project Scope

HETFS Shell Config officially supports five shells:

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

The project owns their native configuration and shell-specific functionality.

Shell| Configuration responsibility| Official link
Bash| Native Bash configuration and functionality| "Bash" (https://www.gnu.org/software/bash/)
Zsh| Native Zsh configuration and functionality| "Zsh" (https://www.zsh.org/)
Fish| Native Fish configuration and functionality| "Fish" (https://fishshell.com/)
PowerShell| Native PowerShell 7+ configuration and functionality| "PowerShell" (https://github.com/PowerShell/PowerShell)
Nushell| Native Nushell configuration and functionality| "Nushell" (https://www.nushell.sh/)

No additional shell is included without an explicit architectural decision.

Platform support MUST be documented and validated independently for each shell.

4. Project Responsibilities

4.1 Shell configuration

Shell Config owns native configuration for the five supported shells.

Responsibilities include:

- Shell initialization.
- Interactive shell behavior.
- Shell-specific environment configuration.
- PATH management within shell configuration.
- Functions and aliases.
- Abbreviations where supported.
- Command completion.
- Prompt integration.
- Key bindings.
- Shell-specific command behavior.

Each implementation MUST follow the native capabilities and conventions of its target shell.

4.2 Platform detection

Shell Config owns platform and capability detection required by its configuration.

Responsibilities include:

- Operating system identification.
- Shell environment identification.
- Executable availability checks.
- Filesystem and path compatibility.
- User-level configuration path discovery.
- Optional feature detection.
- Platform-specific configuration decisions.

Detection MUST use reliable native mechanisms.

The project MUST NOT assume that a shell's operating system, executable locations, or available capabilities are identical across environments.

4.3 Module initialization

Shell Config owns the organization and loading behavior of its configuration modules.

Responsibilities include:

- Defining module boundaries.
- Establishing module prerequisites.
- Loading applicable configuration.
- Checking optional capabilities.
- Handling unavailable integrations.
- Preventing duplicate initialization.
- Maintaining predictable startup behavior.

Each shell MUST use an initialization mechanism appropriate to its native startup model.

4.4 External-tool integration

Shell Config owns shell-side integration with optional external command-line tools.

Examples include:

- "bat" (https://github.com/sharkdp/bat)
- "direnv" (https://github.com/direnv/direnv)
- "eza" (https://github.com/eza-community/eza)
- "fd" (https://github.com/sharkdp/fd)
- "fzf" (https://github.com/junegunn/fzf)
- "ripgrep" (https://github.com/BurntSushi/ripgrep)
- "starship" (https://github.com/starship/starship)
- "yazi" (https://github.com/sxyazi/yazi)
- "zoxide" (https://github.com/ajeetdsouza/zoxide)

These tools are examples of possible integrations, not mandatory dependencies.

Shell Config MAY:

- Detect available executables.
- Initialize supported shell integrations.
- Define shell-level aliases or functions that use available tools.
- Configure shell behavior around optional integrations.
- Document compatibility and prerequisites.

Shell Config MUST NOT:

- Install external tools.
- Update external tools.
- Manage external tool package lifecycles.
- Assume a specific installation method.
- Modify external application configuration without an explicitly established responsibility.

An unavailable optional tool MUST NOT prevent normal shell startup.

4.5 Validation and testing

Shell Config owns validation of its configuration and implementation.

Responsibilities include:

- Shell syntax validation.
- Configuration contract validation.
- Module loading tests.
- Platform compatibility checks.
- Optional integration tests.
- Startup regression tests.
- Deployment safety tests where deployment functionality exists.
- Documentation validation.

Each supported shell MUST have appropriate validation coverage.

5. Configuration Ownership Categories

Every configuration asset introduced into this repository MUST have an identifiable owner and purpose.

5.1 Shell-owned configuration

Native configuration files and modules belong to the implementation for their respective shells.

Examples include:

- Bash initialization and interactive configuration.
- Zsh initialization and interactive configuration.
- Fish configuration and functions.
- PowerShell 7+ shell configuration.
- Nushell configuration and environment definitions.

A shell-specific component MUST NOT introduce syntax or runtime assumptions that belong exclusively to another shell.

5.2 Shared project conventions

Shared conventions define consistent architectural expectations across the five shells.

Examples include:

- Naming conventions.
- Documentation structure.
- Module responsibilities.
- Error-handling expectations.
- Compatibility declarations.
- Validation requirements.

Shared conventions MUST NOT require identical source code or loading mechanisms across shells.

5.3 External-tool integration

External tools retain their native installation, runtime, and configuration behavior.

Shell Config owns only the shell-side integration explicitly implemented within this repository.

The presence of an external executable does not transfer ownership of its native configuration to Shell Config.

5.4 User configuration

Configuration deployment MUST respect the distinction between project-managed implementation and existing user configuration.

Where deployment functionality is implemented, the project MUST document:

- Which files it manages.
- Which files remain user-owned.
- How existing configuration is handled.
- How conflicts are detected.
- How changes are applied safely.
- How configuration can be validated.

The project MUST NOT silently overwrite unrelated user configuration.

6. Out-of-Scope Responsibilities

The following responsibilities are explicitly outside HETFS Shell Config.

6.1 Operating system management

Shell Config does not own:

- Operating system installation.
- Operating system upgrades.
- System provisioning.
- System package management.
- System service management.
- System-level dependency installation.

Shell Config may detect operating system capabilities required by its configuration.

6.2 External-tool lifecycle management

Shell Config does not own:

- Installing external command-line tools.
- Updating external command-line tools.
- Removing external command-line tools.
- Managing package repositories.
- Managing external application versions.

Its responsibility ends at the shell integration boundary.

6.3 Application configuration

Shell Config does not own native configuration for unrelated applications.

Examples include:

- Editor configuration.
- Terminal emulator configuration.
- Application themes.
- Application-specific plugin management.
- Application-specific runtime settings.

Shell Config may provide shell commands or integrations that interact with these applications without managing their internal configuration.

6.4 General-purpose environment provisioning

Shell Config does not provide a general-purpose operating system or development environment provisioning system.

Its environment management responsibilities are limited to shell-specific initialization and runtime behavior.

7. Internal Component Boundaries

The following responsibilities establish the internal architectural separation.

Component| Owns| Does not own
Shell configuration| Native shell behavior and configuration| Other shells' internal implementations
Platform detection| OS, shell, and capability identification| System provisioning
Module initialization| Configuration loading and prerequisites| External software installation
External-tool integration| Shell-side integration| External-tool lifecycle and native configuration
Validation| Configuration and integration verification| Unrelated application testing

Components MUST communicate through documented internal interfaces.

Implementation details SHOULD remain isolated within their respective modules.

8. Shell Isolation and Shared Behavior

8.1 Shell isolation

Each shell MUST have a clearly identifiable configuration boundary.

Shell-specific code MUST NOT be loaded by an incompatible shell.

Configuration MUST NOT assume that another shell's syntax, functions, environment variables, or startup files are available.

8.2 Shared behavior

Equivalent functionality may be provided across multiple shells.

However, equivalent behavior does not require identical implementation.

For example:

- "Bash" (https://www.gnu.org/software/bash/) and "Zsh" (https://www.zsh.org/) may implement completion using different mechanisms.
- "Fish" (https://fishshell.com/) has its own function and completion model.
- "Nushell" (https://www.nushell.sh/) uses structured data and native pipeline semantics.
- "PowerShell" (https://github.com/PowerShell/PowerShell) uses its own object pipeline and profile mechanisms.

The implementation MUST preserve these differences.

8.3 Optional functionality

Shared functionality MUST account for differences in shell capabilities.

A feature that is unavailable in one shell MUST NOT cause that shell's configuration to fail.

Unsupported behavior MUST be documented rather than silently emulated through incompatible assumptions.

9. Integration Boundaries

9.1 Shell and external executable integration

External executable integration MUST follow explicit capability checks.

The integration MUST:

- Verify executable availability.
- Avoid hardcoded installation paths.
- Avoid assuming a particular package manager.
- Handle missing optional tools safely.
- Preserve native shell behavior.
- Document shell and platform compatibility.

9.2 Shell and environment integration

Environment initialization MUST remain specific to the active shell and execution context.

The implementation MUST distinguish between:

- Interactive and non-interactive shells.
- Login and non-login shells where applicable.
- User and system environments.
- Platform-specific paths.
- Required and optional environment variables.

Configuration MUST NOT unnecessarily modify the environment of unrelated processes or execution contexts.

9.3 Shell and application integration

Shell Config MAY provide commands, aliases, functions, or initialization hooks that interact with external applications.

Such integration MUST remain at the shell boundary.

It MUST NOT introduce application-specific configuration management into general shell modules.

10. Dependency Direction

Dependencies within Shell Config MUST remain explicit and minimal.

The following rules apply:

1. A shell-specific module MUST NOT require another shell's runtime.
2. Shared configuration conventions MUST NOT depend on shell-specific implementation details.
3. External-tool integrations MUST remain optional unless explicitly declared otherwise.
4. Platform detection MUST NOT depend on an external application being installed.
5. Module initialization MUST NOT perform software installation or updates.
6. Validation MUST be capable of checking components independently where practical.
7. No module may introduce unnecessary circular dependencies.

Integration SHOULD use documented interfaces rather than hidden state or implicit assumptions.

11. Change Management

Changes MUST respect the ownership boundaries defined in this document.

11.1 Single-component changes

Changes limited to one component SHOULD be implemented and validated independently.

11.2 Cross-shell changes

Changes affecting multiple shells MUST identify all affected implementations.

The change MUST:

1. Identify the affected shells.
2. Establish whether shared behavior is required.
3. Preserve native implementation differences.
4. Update relevant configuration contracts.
5. Validate each affected shell.
6. Document compatibility implications.

11.3 Breaking changes

Changes to documented configuration behavior MUST be treated as potentially breaking changes.

The project MUST document:

- The affected configuration.
- The reason for the change.
- Compatibility implications.
- Migration requirements.
- Validation requirements.

Unrelated configuration MUST NOT be changed without a documented reason.

12. Conflict Resolution

When two components appear to own the same responsibility, the conflict MUST be resolved before implementation proceeds.

Use the following order:

1. Identify the actual responsibility.
2. Consult the ownership definitions in this document.
3. Identify the authoritative component.
4. Separate shared conventions from shell-specific implementation.
5. Define the expected interface.
6. Update affected architecture documentation.
7. Remove or consolidate duplicate functionality through an explicit change.

Do not resolve ownership conflicts by introducing hidden dependencies or duplicated configuration.

13. Testing and Validation Responsibilities

The project MUST validate each supported shell independently.

Shell| Validation responsibility
Bash| Syntax, initialization, module loading, and supported integrations
Zsh| Syntax, initialization, module loading, and supported integrations
Fish| Syntax, configuration loading, functions, and supported integrations
PowerShell| PowerShell 7+ parsing, initialization, module loading, and supported integrations
Nushell| Syntax, configuration loading, environment behavior, and supported integrations

Shared validation SHOULD cover:

- Platform detection.
- Configuration contracts.
- Module isolation.
- Optional dependency handling.
- Startup performance.
- Regression behavior.
- Deployment safety where applicable.

A successful test for one shell MUST NOT be treated as evidence of compatibility with another shell.

14. Security and Reliability

All components MUST preserve the following requirements:

- Do not execute untrusted remote scripts automatically.
- Do not install or update software during normal shell startup.
- Do not assume administrative privileges.
- Do not expose secrets through configuration files or diagnostics.
- Validate external executable availability before integration.
- Handle user-controlled environment variables safely.
- Avoid destructive filesystem operations during initialization.
- Do not silently suppress failures that affect required functionality.
- Keep optional integrations from becoming mandatory startup dependencies.

Each component remains responsible for the security and reliability of its implementation.

15. Decisions That Require Explicit Approval

The following decisions require documentation before implementation:

- Adding another supported shell.
- Making an external tool a mandatory dependency.
- Introducing shared configuration mechanisms that affect multiple shells.
- Changing configuration deployment ownership.
- Introducing system-level configuration responsibilities.
- Adding application-specific configuration management.
- Changing documented startup or initialization behavior.

These decisions MUST NOT be introduced through undocumented implementation assumptions.

16. Acceptance Criteria

This document is considered accepted as an architectural policy when:

- The five official shells are explicitly defined.
- Shell Config's primary responsibilities are documented.
- In-scope and out-of-scope responsibilities are distinguishable.
- Internal component ownership is established.
- Shell-specific implementations remain isolated.
- Shared conventions preserve native shell behavior.
- External-tool integration remains separate from installation and lifecycle management.
- Configuration ownership and deployment safety are documented.
- Cross-shell changes have explicit validation requirements.
- Security and reliability boundaries are established.

17. Related Architecture Documents

- "Architecture Overview" (./overview.md)
- "Architecture" (./architecture.md)
- "Shell Support" (./shell-support.md)
- "Configuration Contract" (./configuration-contract.md)
- "Module Design" (./module-design.md)

---

<div align="center">HETFS LTD. — Code for a Brighter Future

</div>
