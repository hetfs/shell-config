

<div align="center">

#  Configuration Contract

Predictable initialization. Explicit ownership. Safe configuration.

</div>

---

## 1. Purpose

This document defines the configuration contract for HETFS Shell Config.

It establishes the rules governing how configuration components are organized, initialized, integrated, validated, and maintained across the five officially supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Fish](https://fishshell.com/)
- [Nushell](https://www.nushell.sh/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Zsh](https://www.zsh.org/)

The contract ensures that configuration remains modular, predictable, portable, and maintainable without compromising native shell behavior.

All configuration implementations must comply with the requirements defined in this document.

## 2. Configuration Principles

Every configuration component must follow these principles.

### 2.1 Native configuration

Each shell must use its native configuration language and initialization mechanisms.

Configuration must not depend on another shell's runtime or syntax.

### 2.2 Explicit ownership

Every configuration file and component must have a clearly defined owner.

Shell Config must not silently take ownership of user-managed configuration, external tool configuration, or files maintained by another HETFS repository.

### 2.3 Predictable initialization

Configuration loading must follow a documented initialization contract.

Startup behavior must not depend on network access, package installation, or unrelated external services.

### 2.4 Safe execution

Configuration must avoid destructive operations, unnecessary environment changes, and unexpected command execution.

### 2.5 Modular design

Configuration responsibilities must be separated into logical components with explicit dependencies.

### 2.6 Graceful degradation

Optional functionality must not become a requirement for normal shell operation.

### 2.7 Idempotent behavior

Repeated initialization or deployment must not introduce unnecessary state changes.

## 3. Configuration Ownership

Configuration ownership defines which component is responsible for maintaining a configuration asset.

The project recognizes four ownership categories.

| Ownership category | Responsibility |
| --- | --- |
| Shell Config-owned | Native shell configuration maintained by this repository |
| User-owned | Existing personal configuration outside repository ownership |
| External tool-owned | Configuration maintained by an external application or tool |
| HETFS repository-owned | Configuration maintained by another HETFS repository |

### 3.1 Shell Config-owned configuration

Shell Config may maintain:

- Shell-specific initialization components.
- Shell functions and aliases.
- Shell options.
- Completion configuration.
- Key bindings.
- Shell-specific environment initialization.
- Optional tool initialization components.

These assets must remain within the documented scope of the repository.

### 3.2 User-owned configuration

Existing user configuration must be treated as user-owned unless an explicit ownership agreement states otherwise.

The project must not:

- Overwrite existing user configuration silently.
- Delete unrelated configuration.
- Replace user-defined functions or aliases without documentation.
- Modify files outside its deployment scope.
- Assume that an existing configuration file is safe to replace.

### 3.3 External tool configuration

External tools retain ownership of their native configuration formats and behavior.

Shell Config may initialize an integration without taking ownership of the tool's configuration files.

For example, initializing `fzf` does not automatically grant Shell Config ownership of `fzf` options or theme configuration.

### 3.4 HETFS repository boundaries

Shell Config must respect the responsibilities of related HETFS repositories.

| Repository | Configuration ownership |
| --- | --- |
| `hetfs/shell-config` | Native configuration for Bash, Fish, Nushell, PowerShell, and Zsh |
| `hetfs/powershell-profile` | Dedicated PowerShell profile implementation |
| `hetfs/archdotfiles` | User-level dotfiles, configuration assets, templates, and chezmoi management |
| `hetfs/nvim-config` | Neovim configuration |
| `hetfs/Arch-hyprland` | System installation, package management, dependencies, and deployment integration |

Cross-repository integration must use explicit contracts.

Duplicating configuration ownership is prohibited unless an architecture decision explicitly authorizes it.

## 4. Configuration Entry Points

Each supported shell must use its native configuration entry points.

The project must document:

- Which native configuration entry points it supports.
- Which startup modes apply.
- Which components are loaded.
- Which components are interactive-only.
- Which components are platform-specific.
- Which components are optional.

### 4.1 Shell-specific initialization

Configuration loading must respect native shell startup behavior.

| Shell | Initialization considerations |
| --- | --- |
| Bash | Login, non-login, interactive, and non-interactive startup |
| Fish | Native configuration and interactive initialization |
| Nushell | Environment and configuration initialization |
| PowerShell | Profile scopes and host-specific initialization |
| Zsh | Startup file precedence and interactive/login behavior |

### 4.2 Interactive and non-interactive behavior

Interactive functionality must not be loaded unnecessarily in non-interactive sessions.

Examples of interactive-only functionality include:

- Prompt initialization.
- Interactive key bindings.
- Command-line fuzzy completion.
- Interactive shell widgets.
- Terminal-specific behavior.

Environment initialization required by non-interactive commands must remain separate from interactive configuration.

### 4.3 Startup safety

Normal shell startup must not:

- Install software.
- Update packages.
- Download remote dependencies.
- Modify unrelated configuration files.
- Perform destructive filesystem operations.
- Require administrative privileges.
- Depend on network connectivity.

Installation and deployment operations must remain separate from runtime initialization.

## 5. Configuration Module Contract

Modules are the primary units of configuration organization.

Each module must have a defined responsibility and predictable initialization behavior.

### 5.1 Required module metadata

Every independently maintained module must document:

| Attribute | Description |
| --- | --- |
| Name | Unique module identifier |
| Responsibility | Function provided by the module |
| Target shell | Shell or shells supported |
| Platform support | Supported operating systems and environments |
| Prerequisites | Required executables, features, or configuration |
| Dependencies | Other modules required for initialization |
| Initialization mode | Interactive, non-interactive, or both |
| Failure behavior | Expected behavior when initialization fails |
| Validation | Tests required to verify the module |

Metadata may be maintained in documentation or structured configuration, depending on the implementation architecture.

### 5.2 Module independence

Modules should remain independently maintainable.

A module must not depend on unrelated functionality.

For example:

- Completion must not require prompt initialization.
- Directory navigation must not require fuzzy finding.
- Prompt initialization must not require a file manager.
- Core environment initialization must not require optional tool integrations.

### 5.3 Module loading

Modules must be loaded only when their prerequisites are satisfied.

The loading mechanism must:

- Use native shell capabilities.
- Preserve predictable initialization order.
- Avoid circular dependencies.
- Prevent accidental cross-shell loading.
- Handle unavailable optional modules safely.

The exact loading implementation is shell-specific.

### 5.4 Module failure behavior

Failure behavior must be defined according to module importance.

| Module type | Failure behavior |
| --- | --- |
| Required core configuration | Report the failure |
| Optional integration | Skip or disable the affected integration |
| Unsupported platform feature | Skip the affected behavior |
| Missing optional executable | Continue without the integration |
| Invalid module configuration | Report the configuration error |

Optional failures must not unnecessarily prevent the shell from starting.

## 6. Environment Management Contract

Environment initialization establishes the variables and paths required by the shell configuration.

### 6.1 Environment variables

Environment variable management must follow these rules:

- Preserve existing values unless an explicit override is documented.
- Avoid unnecessary variable creation.
- Avoid conflicting assignments.
- Use platform-appropriate values.
- Document variables introduced by the project.
- Avoid exposing secrets or sensitive information.

### 6.2 PATH management

`PATH` modifications must be safe and predictable.

The implementation must:

- Avoid duplicate entries.
- Preserve existing entries.
- Respect platform-specific path separators.
- Avoid hardcoded user-specific directories.
- Check directory availability where appropriate.
- Avoid unnecessary filesystem operations.

`PATH` modifications must not silently remove user-defined entries.

### 6.3 Environment scope

Environment changes should remain scoped to the current shell process and its child processes.

Persistent system-level or user-level environment changes require an explicit deployment contract.

### 6.4 Environment preservation

Configuration must not unexpectedly modify:

- Existing user environment variables.
- Native shell environment behavior.
- Unrelated executable search paths.
- Application-specific environment settings.

Any intentional override must be documented.

## 7. Optional Integration Contract

External tools are optional integration targets.

Their installation and lifecycle remain outside the normal shell initialization process.

### 7.1 Integration prerequisites

Every integration must define:

- Executable name.
- Supported shells.
- Supported operating systems.
- Required version or capability.
- Initialization command or mechanism.
- Configuration ownership.
- Failure behavior.
- Validation requirements.

### 7.2 Executable discovery

The configuration must verify executable availability before invoking an external tool.

Detection must:

- Use native shell discovery mechanisms.
- Avoid hardcoded installation paths.
- Account for platform differences.
- Handle missing executables safely.
- Avoid repeated expensive discovery operations.

### 7.3 Initialization

External tool initialization must follow the tool's documented integration mechanism.

The project must not assume that all integrations use the same initialization strategy.

### 7.4 Missing integrations

When an optional tool is unavailable:

- Skip its initialization.
- Preserve normal shell functionality.
- Avoid automatic installation.
- Avoid unnecessary error output.

### 7.5 Integration isolation

Each integration must operate independently.

A failure in one optional integration must not prevent unrelated integrations from loading.

## 8. Functions, Aliases, and Command Overrides

Shell functions and aliases must have clear responsibilities.

### 8.1 Naming

Project-defined functions and aliases should use documented naming conventions.

Names must avoid unnecessary collisions with native shell commands and common system utilities.

### 8.2 Native command preservation

The project must not override native commands without a documented reason.

Any intentional override must define:

- Its purpose.
- Its expected behavior.
- Its portability limitations.
- Its interaction with the original command.

### 8.3 Function behavior

Functions should:

- Have a clearly defined purpose.
- Validate required arguments.
- Preserve meaningful exit codes.
- Avoid unnecessary global state.
- Handle missing dependencies.
- Document side effects.

### 8.4 Alias restrictions

Aliases should be used for simple command substitutions.

Complex behavior should use functions or native shell constructs appropriate to the target shell.

## 9. Prompt and Interactive Behavior

Prompt configuration is an optional interactive capability.

### 9.1 Prompt initialization

Prompt initialization must:

- Run only in appropriate interactive contexts.
- Detect executable availability.
- Avoid assuming a specific terminal emulator.
- Preserve documented user preferences.
- Fail safely when the prompt engine is unavailable.

### 9.2 Key bindings

Key bindings must respect native shell behavior.

Configuration must avoid unnecessary conflicts with existing bindings.

### 9.3 Terminal compatibility

Interactive configuration must not assume that all terminals support identical capabilities.

Terminal-specific behavior must be detected or explicitly documented.

## 10. Configuration Deployment Contract

Configuration deployment is separate from normal shell startup.

Where deployment functionality is introduced, it must follow an explicit ownership and conflict-resolution model.

### 10.1 Deployment requirements

Deployment must:

- Identify the source and destination.
- Validate required prerequisites.
- Check existing configuration.
- Respect file ownership.
- Detect conflicting state.
- Avoid unnecessary writes.
- Preserve unrelated user data.
- Report failures clearly.

### 10.2 Idempotency

Repeated deployment with unchanged inputs must not introduce unnecessary changes.

Idempotency must be verified through automated tests.

### 10.3 Conflict handling

Existing configuration must not be overwritten silently.

The deployment mechanism must define how it handles:

- Missing destination files.
- Existing managed files.
- Existing unmanaged files.
- Modified managed files.
- Invalid configuration.
- Permission failures.

### 10.4 Atomicity and recovery

Where deployment replaces or generates files, it should avoid leaving partially written configuration.

Failure handling must preserve the previous valid state where practical.

### 10.5 No implicit installation

Deployment must not silently install or update unrelated applications.

Any software installation capability requires a separately documented responsibility and explicit user authorization.

## 11. Error Handling and Diagnostics

Configuration errors must be understandable and actionable.

### 11.1 Error categories

Errors should be classified as:

- Initialization errors.
- Missing prerequisites.
- Unsupported capabilities.
- Invalid configuration.
- Optional integration failures.
- Deployment failures.

### 11.2 Diagnostic behavior

Diagnostics should:

- Identify the affected component.
- Explain the failure.
- Avoid exposing secrets.
- Avoid unnecessary startup noise.
- Distinguish required failures from optional failures.

### 11.3 Exit status

Configuration components must not unexpectedly change the exit status of unrelated shell operations.

Functions and scripts must preserve meaningful exit codes.

## 12. Performance Contract

Configuration initialization must minimize unnecessary work.

The implementation should avoid:

- Repeated executable discovery.
- Unnecessary external processes.
- Redundant filesystem checks.
- Expensive command substitutions.
- Unnecessary module loading.
- Network-dependent initialization.

Optional integrations should only initialize when their prerequisites are satisfied.

Performance requirements must be measured in representative environments before numerical targets are established.

## 13. Security Contract

Shell configuration is executable code and must follow secure implementation practices.

The following requirements apply:

- Never execute untrusted remote scripts automatically.
- Never install dependencies during normal shell startup.
- Avoid unnecessary privilege escalation.
- Never hardcode credentials or secrets.
- Validate externally supplied inputs where relevant.
- Handle user-controlled environment variables safely.
- Avoid unsafe evaluation of untrusted data.
- Keep deployment operations separate from runtime initialization.
- Respect user configuration ownership.

External executable availability does not establish trust.

## 14. Validation Requirements

Every configuration component must have appropriate validation coverage.

### 14.1 Static validation

Verify:

- Native shell syntax.
- Configuration formatting.
- Naming conventions.
- Module metadata.
- Documentation requirements.

### 14.2 Runtime validation

Verify:

- Correct initialization.
- Expected environment changes.
- Interactive and non-interactive behavior.
- Module isolation.
- Error handling.
- Optional integration behavior.

### 14.3 Regression validation

Verify:

- Existing environment preservation.
- Native shell behavior.
- `PATH` integrity.
- Exit status preservation.
- Startup performance.
- Deployment idempotency where applicable.

### 14.4 Platform validation

Configuration must be tested against its declared shell and platform compatibility.

Passing validation in one environment does not establish compatibility in another.

## 15. Architectural Constraints

The following constraints are mandatory:

1. Each shell must use native configuration mechanisms.
2. Shell-specific configuration must remain isolated.
3. Configuration ownership must be explicit.
4. Normal startup must not install, update, or download dependencies.
5. Interactive-only functionality must not be loaded unnecessarily in non-interactive sessions.
6. Environment changes must preserve existing user values unless an override is documented.
7. `PATH` modifications must avoid duplicate entries and preserve existing paths.
8. Core configuration must remain independent of optional integrations.
9. Optional integrations must fail safely.
10. External tool configuration must retain its designated owner.
11. Deployment must remain separate from runtime initialization.
12. Existing unmanaged user configuration must not be overwritten silently.
13. Modules must have documented responsibilities and prerequisites.
14. Configuration changes must have appropriate validation coverage.

## 16. Future Configuration Decisions

The following implementation details remain open until the relevant architecture decisions are finalized:

- Repository directory structure.
- Shell-specific entry point locations.
- Module loading mechanisms.
- Module naming conventions.
- Structured module metadata format.
- Configuration deployment interface.
- Existing-file conflict resolution strategy.
- Diagnostic and logging conventions.
- Startup performance targets.
- Cross-repository integration interfaces.

These decisions must be documented before implementation depends on them.

## 17. Acceptance Criteria

This configuration contract is accepted when:

- Configuration ownership categories are defined.
- Native shell initialization requirements are documented.
- Interactive and non-interactive behavior is distinguished.
- Module metadata and dependency requirements are established.
- Environment and `PATH` management rules are defined.
- Optional integration requirements are explicit.
- Function, alias, and command override behavior is governed.
- Deployment safety and idempotency requirements are established.
- Error handling and diagnostics are documented.
- Security and performance constraints are defined.
- Validation requirements cover individual components and integrations.
- Outstanding implementation decisions are tracked.

---

<div align="center">

HETFS LTD. — Code for a Brighter Future

</div>
