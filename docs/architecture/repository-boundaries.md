# Repository Boundaries

**Project:** HETFS Shell Config
**Document:** Repository Boundaries
**Status:** Proposed
**Version:** 1.0
**Last Updated:** 2026-12-20

---

## 1. Purpose

This document defines the ownership boundaries between HETFS repositories that participate in shell configuration, user environment management, system provisioning, and development tooling.

Its purpose is to:

- Establish a clear source of truth for each configuration domain.
- Prevent duplicated configuration and conflicting implementations.
- Define responsibilities between repositories.
- Establish safe integration and dependency boundaries.
- Clarify which repository owns installation, configuration, deployment, and runtime behavior.
- Provide rules for coordinating changes across repositories.

A repository may integrate with another repository without taking ownership of its implementation or configuration assets.

## 2. Boundary Principles

All participating repositories MUST follow these principles.

### 2.1 Single source of truth

Every managed configuration domain MUST have one authoritative owner.

Other repositories may consume, reference, validate, or integrate with that configuration through an explicit contract. They MUST NOT maintain competing copies of the same configuration.

### 2.2 Separation of responsibilities

Each repository MUST own a clearly defined engineering responsibility.

For example:

- System provisioning is different from user configuration management.
- Shell initialization is different from PowerShell profile management.
- Shell configuration is different from terminal emulator configuration.
- Installing an external tool is different from configuring its behavior.

### 2.3 Explicit integration

Cross-repository integration MUST be intentional and documented.

Repositories MUST NOT depend on undocumented paths, implicit environment variables, private implementation details, or assumptions about another repository's internal structure.

### 2.4 No duplicated ownership

A repository MUST NOT independently implement functionality that already belongs to another HETFS repository unless an explicit architectural decision authorizes that responsibility.

### 2.5 Independent evolution

Each repository SHOULD remain independently maintainable, testable, and releasable within its defined scope.

Changes to one repository SHOULD NOT require unrelated repositories to change.

## 3. Repository Ownership

### 3.1 Shell Config

**Repository:** `hetfs/shell-config`

**Primary responsibility:** Shell-specific configuration and functionality across the five officially supported shells.

**Supported shells:**

1. Bash
2. Zsh
3. Fish
4. PowerShell 7+
5. Nushell

**Shell Config owns:**

- Shell-specific initialization and configuration.
- Shell functions and aliases within its approved scope.
- Shell environment integration.
- Shell-specific interactive behavior.
- Shell module organization and loading.
- Shell capability and platform detection.
- Optional integrations with external command-line tools.
- Shell configuration validation and automated tests.
- Documentation for supported shell behavior.

**Shell Config does not own:**

- Dedicated PowerShell profile management.
- User dotfiles and chezmoi source management.
- Operating system installation or package management.
- Neovim configuration.
- Terminal emulator configuration.
- Installation, updating, or lifecycle management of external tools.
- Configuration files belonging to external applications.

**Ownership rule:** Shell Config owns shell behavior, not the entire user development environment.

### 3.2 PowerShell Profile

**Repository:** `hetfs/powershell-profile`

**Primary responsibility:** Dedicated PowerShell 7+ profile implementation and management.

**PowerShell Profile owns:**

- PowerShell profile lifecycle management.
- PowerShell profile installation and deployment behavior.
- Profile-specific configuration.
- Profile-specific functions, aliases, and integrations.
- Profile validation and diagnostics.
- PowerShell profile documentation and tests.

Shell Config MUST NOT duplicate the profile management implementation.

Where both repositories need PowerShell functionality, their responsibilities MUST be separated through an explicit integration contract.

The contract MUST clarify:

- Which repository owns profile entry points.
- Which repository owns reusable shell configuration.
- How configuration is loaded or consumed.
- How initialization order is determined.
- How errors and missing dependencies are handled.
- How each repository validates its own responsibilities.

The exact integration mechanism remains an architectural decision. Neither repository should assume ownership of the other's files or internal loading behavior.

**Ownership rule:** PowerShell Profile owns dedicated PowerShell profile management. Shell Config owns only its explicitly assigned shell configuration responsibilities.

### 3.3 Archdotfiles

**Repository:** `hetfs/archdotfiles`

**Primary responsibility:** User-level dotfiles, configuration assets, templates, and chezmoi management.

**Archdotfiles owns:**

- User-level configuration assets.
- Dotfiles and application configuration templates.
- chezmoi source structure and management.
- User configuration deployment through chezmoi.
- Configuration assets intended to persist across supported user environments.
- Documentation for managed user-level configuration.

**Archdotfiles does not own:**

- Operating system installation.
- System package management.
- Shell Config's internal shell implementation.
- PowerShell Profile's dedicated profile management implementation.
- Neovim's internal plugin and runtime implementation.
- External application installation and update mechanisms unless explicitly assigned.

Shell Config MUST NOT become a competing source of truth for user-level dotfiles.

Where shell configuration assets are deployed or managed through Archdotfiles, the integration MUST preserve the ownership of the underlying implementation.

**Ownership rule:** Archdotfiles is the source of truth for user-level dotfiles and chezmoi-managed configuration assets.

### 3.4 Arch-Hyprland

**Repository:** `hetfs/Arch-hyprland`

**Primary responsibility:** Arch Linux system installation, package management, system dependencies, and deployment integration.

**Arch-Hyprland owns:**

- Arch Linux installation workflows.
- System package management.
- System-level dependencies.
- System configuration and provisioning.
- Installation and deployment orchestration.
- Integration with user configuration management.
- Validation of system installation workflows.

Arch-Hyprland consumes Archdotfiles for user-level configuration management. It MUST NOT become a competing source of truth for those dotfiles.

Arch-Hyprland may install packages required by Shell Config or other HETFS components, but package installation does not transfer ownership of their configuration or implementation.

For example:

- Arch-Hyprland may install a shell package.
- Shell Config owns the shell-specific configuration within its scope.
- Archdotfiles owns user-level configuration assets managed through chezmoi.
- An external application retains ownership of its own native configuration format and runtime.

**Ownership rule:** Arch-Hyprland owns system provisioning and deployment integration, not the implementation of every tool or user configuration it installs.

### 3.5 Neovim Config

**Repository:** `hetfs/nvim-config`

**Primary responsibility:** Neovim configuration and its development environment.

**Neovim Config owns:**

- Neovim runtime configuration.
- Plugin management.
- Editor options and key mappings.
- Language and development integrations.
- Neovim-specific automation.
- Neovim validation and documentation.

Shell Config may provide shell-level integration for launching or interacting with Neovim where appropriate.

Shell Config MUST NOT:

- Maintain Neovim plugin configuration.
- Duplicate Neovim runtime settings.
- Manage Neovim plugin installation.
- Introduce Neovim-specific configuration into general shell modules.

Neovim Config remains independently responsible for its editor implementation.

**Ownership rule:** Neovim Config owns Neovim behavior. Shell Config may integrate with the editor at the shell boundary without taking ownership of its internals.

## 4. Ownership Matrix

| Responsibility | Primary owner | Integration responsibilities |
| --- | --- | --- |
| Bash configuration | Shell Config | Archdotfiles may manage deployed user assets |
| Zsh configuration | Shell Config | Archdotfiles may manage deployed user assets |
| Fish configuration | Shell Config | Archdotfiles may manage deployed user assets |
| Nushell configuration | Shell Config | Archdotfiles may manage deployed user assets |
| PowerShell shell configuration | Defined by explicit cross-repository contract | Shell Config and PowerShell Profile |
| PowerShell profile lifecycle | PowerShell Profile | May consume approved shell configuration |
| User-level dotfiles | Archdotfiles | Consumed by relevant environments |
| chezmoi management | Archdotfiles | Invoked by deployment workflows |
| Arch Linux installation | Arch-Hyprland | Installs system prerequisites |
| System package management | Arch-Hyprland | Provides required dependencies |
| System deployment integration | Arch-Hyprland | Coordinates other repositories |
| Neovim runtime and plugins | Neovim Config | Shell-level invocation may be supported |
| Terminal emulator configuration | Outside Shell Config | Must have an explicitly established owner |
| External tool installation | Depends on the owning deployment or package-management project | Shell Config detects and integrates available tools |
| External tool native configuration | Explicitly assigned configuration owner | Other repositories may consume it |

The PowerShell shell-configuration boundary requires an explicit contract before implementation. The matrix does not authorize duplicated profile ownership.

## 5. Configuration Ownership Categories

Every configuration asset introduced into the HETFS ecosystem MUST have an identifiable owner.

### 5.1 Repository-owned implementation

Implementation files belong to the repository responsible for the corresponding functionality.

Examples:

- Shell Config owns its shell modules.
- PowerShell Profile owns its profile management implementation.
- Neovim Config owns its Neovim runtime configuration.

Another repository MUST NOT modify these implementation files as part of an unrelated deployment workflow.

### 5.2 User-owned configuration

User-level configuration assets managed through chezmoi belong to Archdotfiles.

Other repositories may provide integration points, prerequisites, or deployment support. They MUST NOT maintain competing copies.

### 5.3 External tool configuration

External applications retain their native configuration formats and runtime behavior.

A HETFS repository may own a managed configuration asset for an external application when that responsibility is explicitly assigned.

The assignment MUST identify:

- The authoritative repository.
- The configuration file or asset.
- The deployment mechanism.
- The expected application compatibility.
- The validation responsibility.

The fact that Shell Config invokes an external tool does not make Shell Config the owner of that tool's configuration.

### 5.4 System configuration

System-level configuration and provisioning belong to the repository responsible for the operating system and deployment workflow.

For Arch Linux, this responsibility belongs to Arch-Hyprland.

Shell Config MUST NOT silently assume system-administration responsibilities.

## 6. Integration Boundaries

### 6.1 Shell Config and PowerShell Profile

The two repositories must maintain separate responsibilities despite both participating in PowerShell environments.

The integration MUST:

- Preserve PowerShell 7+ as the supported baseline.
- Avoid duplicated profile entry points and lifecycle management.
- Define initialization ownership.
- Avoid circular loading dependencies.
- Handle unavailable or incompatible components safely.
- Allow independent validation of each repository.

No integration path, file location, or loading mechanism is considered approved until documented in both repositories.

### 6.2 Shell Config and Archdotfiles

Shell Config provides shell-specific behavior. Archdotfiles manages user-level configuration assets.

Integration MUST preserve this distinction.

The repositories SHOULD document:

- Which assets are implemented by Shell Config.
- Which assets are deployed by Archdotfiles.
- How configuration updates are delivered.
- How user modifications are protected.
- How compatibility is maintained across versions.

Archdotfiles MUST NOT become a second implementation of Shell Config modules.

Shell Config MUST NOT introduce an independent dotfiles deployment mechanism that conflicts with chezmoi ownership.

### 6.3 Arch-Hyprland and Archdotfiles

Arch-Hyprland owns system provisioning and deployment integration.

Archdotfiles owns user-level dotfiles and chezmoi management.

Arch-Hyprland may:

- Check for required prerequisites.
- Install system dependencies.
- Invoke approved deployment workflows.
- Verify deployment outcomes.
- Report integration failures.

Arch-Hyprland MUST NOT maintain a parallel copy of Archdotfiles configuration assets.

### 6.4 Shell Config and Arch-Hyprland

Shell Config MUST remain independent of Arch-Hyprland's installation implementation.

It MUST NOT require the Arch-Hyprland installer to function.

Arch-Hyprland may install supported shells and required dependencies. Shell Config must detect available capabilities and operate according to its documented compatibility rules.

Shell Config MUST NOT assume that every supported environment uses Arch Linux.

### 6.5 Shell Config and Neovim Config

Shell Config may provide shell-level commands or integrations that interact with Neovim.

Neovim Config owns editor behavior and runtime configuration.

Neither repository should duplicate the other's implementation.

### 6.6 Terminal Emulator Configuration

Terminal emulator configuration is outside Shell Config's scope.

Shell Config may detect terminal capabilities and adapt shell behavior where necessary.

It MUST NOT own terminal emulator themes, key bindings, fonts, window management, or application-specific configuration.

WezTerm configuration remains outside this repository.

## 7. Dependency Direction

Cross-repository dependencies MUST remain explicit and minimal.

The following rules apply:

1. Shell Config MUST NOT require Arch-Hyprland to run.
2. Shell Config MUST NOT require Archdotfiles to provide its core shell implementation.
3. Arch-Hyprland may integrate with Archdotfiles deployment workflows.
4. Archdotfiles MUST NOT depend on private implementation details of Shell Config.
5. PowerShell Profile and Shell Config MUST use a documented integration contract.
6. Neovim Config MUST remain independent of Shell Config's internal modules.
7. No repository may create a circular dependency with another HETFS repository.

Integration SHOULD use documented interfaces and stable contracts rather than internal implementation details.

## 8. Change Coordination

A change that affects multiple repositories MUST identify all affected owners before implementation.

### 8.1 Single-repository changes

A change that remains within one repository's ownership boundary SHOULD be implemented and validated independently.

### 8.2 Cross-repository changes

A cross-repository change MUST:

1. Identify the affected repositories.
2. Identify the authoritative owner of the affected behavior or asset.
3. Define the integration contract.
4. Document compatibility requirements.
5. Identify required updates in dependent repositories.
6. Validate each affected repository.
7. Document rollout and recovery expectations.

### 8.3 Breaking changes

Changes to a documented integration contract MUST be treated as potentially breaking changes.

The owning repository MUST document:

- The changed contract.
- The affected consumers.
- Migration requirements.
- Compatibility expectations.
- Validation requirements.

A repository MUST NOT silently change another repository's expected interface.

## 9. Conflict Resolution

When two repositories appear to own the same responsibility, the conflict MUST be resolved before implementation proceeds.

Use the following order:

1. Identify the actual responsibility, not merely the file location.
2. Consult the ownership definitions in this document.
3. Identify the authoritative source of truth.
4. Separate implementation, deployment, and runtime responsibilities.
5. Document the agreed integration contract.
6. Update affected architecture documentation.
7. Remove or migrate duplicate ownership through an explicit change.

Do not resolve ownership conflicts by copying configuration between repositories or introducing hidden synchronization mechanisms.

## 10. Testing and Validation Responsibilities

Each repository MUST validate its own implementation.

| Repository | Validation responsibility |
| --- | --- |
| Shell Config | Shell syntax, module loading, runtime behavior, platform compatibility, and integration tests |
| PowerShell Profile | PowerShell parsing, profile lifecycle, deployment safety, and profile behavior |
| Archdotfiles | chezmoi validation, template correctness, configuration deployment, and user asset integrity |
| Arch-Hyprland | Installation workflows, package dependencies, system configuration, and deployment integration |
| Neovim Config | Neovim configuration loading, plugin behavior, and editor-specific tests |

Cross-repository integration tests SHOULD verify documented contracts without duplicating the full test suite of another repository.

A successful integration test does not transfer implementation ownership.

## 11. Security and Reliability

All repositories MUST preserve the following boundaries:

- Do not execute another repository's implementation without an explicit integration contract.
- Do not overwrite user-owned configuration without an approved ownership and conflict-resolution policy.
- Do not assume administrative privileges where they are not required.
- Do not introduce network-dependent behavior into shell startup.
- Do not expose secrets through configuration files, logs, or diagnostics.
- Do not silently suppress failures that affect required functionality.
- Do not use undocumented paths or implicit state as cross-repository interfaces.

Each repository remains responsible for the security and reliability of its own implementation.

## 12. Decisions That Require Explicit Approval

The following details remain open until agreed and documented:

- The precise PowerShell integration contract between Shell Config and PowerShell Profile.
- The deployment interface between Shell Config and Archdotfiles.
- Cross-repository version compatibility requirements.
- Shared metadata or manifest formats, if needed.
- Release coordination for breaking integration changes.
- Ownership of any future shared configuration assets.
- Ownership of terminal emulator configuration outside Shell Config.

These decisions MUST NOT be implemented through assumptions or undocumented conventions.

## 13. Acceptance Criteria

This document is considered implemented as an architectural policy when:

- Every participating repository has a defined primary responsibility.
- Each configuration domain has one authoritative owner.
- Shell Config retains its five-shell scope.
- PowerShell Profile retains dedicated profile management ownership.
- Archdotfiles remains the source of truth for user-level dotfiles and chezmoi management.
- Arch-Hyprland retains system installation and deployment integration ownership.
- Neovim Config retains editor implementation ownership.
- Terminal emulator configuration remains outside Shell Config.
- Cross-repository dependencies use documented contracts.
- Duplicate configuration ownership is prevented.
- Changes affecting multiple repositories have an explicit coordination process.
- Each repository validates its own implementation and integration responsibilities.

## 14. Related Architecture Documents

- [Architecture Overview](./overview.md)
- [Architecture](./architecture.md)
- [Shell and Platform Support](./shell-and-platform-support.md)
- [Configuration Contract](./configuration-contract.md)

---

<div align="center">

HETFS LTD. — Code for a Brighter Future

</div>
