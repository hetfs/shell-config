# HETFS Shell Config — External Tool Integration

**Project:** HETFS Shell Config
**Document:** External Tool Integration
**Status:** Proposed
**Version:** 1.0
**Last Updated:** 2026-12-21

---

## 1. Purpose

This document defines the architecture and engineering requirements for integrating external command-line tools with HETFS Shell Config.

It establishes a consistent integration model across the five officially supported shells:

- [Bash](https://www.gnu.org/software/bash/)
- [Zsh](https://www.zsh.org/)
- [Fish](https://fishshell.com/)
- [PowerShell 7+](https://github.com/PowerShell/PowerShell)
- [Nushell](https://www.nushell.sh/)

The document covers executable discovery, capability detection, shell initialization, command integration, completion support, optional features, compatibility, and failure handling.

The primary objective is to provide consistent shell-side integrations without making Shell Config responsible for installing, updating, or maintaining external applications.

## 2. Scope

### 2.1 In scope

HETFS Shell Config may provide:

- External command discovery.
- Executable availability checks.
- Version and capability detection.
- Shell-specific initialization.
- Optional aliases and functions.
- Command wrappers where explicitly justified.
- Shell completion integration.
- Prompt integration.
- Optional interactive enhancements.
- Graceful handling of missing or incompatible tools.
- Integration validation and diagnostics.

### 2.2 Out of scope

HETFS Shell Config does not own:

- Installing external tools.
- Updating or removing external tools.
- Managing operating-system packages.
- Managing system-wide dependencies.
- Defining package-manager policies.
- Maintaining native configuration files belonging to external tools.
- Managing terminal emulator configuration.
- Replacing native shell functionality without an explicit architectural decision.

These responsibilities remain outside the scope of this project.

## 3. Architectural principles

### 3.1 Optional by default

External tools are optional unless an explicit dependency decision establishes otherwise.

A missing optional executable must not prevent a shell from starting or disable unrelated functionality.

### 3.2 Native-first integration

Integrations must use documented, supported mechanisms provided by the target shell and external tool.

Shell Config must not introduce unnecessary compatibility layers or replace native shell behavior merely to create uniformity.

### 3.3 Explicit capability detection

Executable presence does not prove that every integration feature is supported.

An integration must verify the capabilities it requires before enabling them.

For example:

- An executable may exist but be incompatible with the expected interface.
- A tool may be installed without its shell integration component.
- A completion definition may require a particular tool version.
- A prompt integration may require interactive shell execution.

### 3.4 Graceful degradation

When an optional integration is unavailable, Shell Config must continue with the remaining supported functionality.

Failures must be isolated to the affected integration.

### 3.5 Clear ownership

Shell Config owns the shell-side integration code. It does not assume ownership of external applications or their native configuration systems.

### 3.6 Cross-shell consistency

Shell Config should provide consistent behavior where practical while respecting differences in shell syntax, execution models, environment handling, and completion systems.

### 3.7 Minimal startup overhead

Integrations must not introduce unnecessary startup processes, repeated executable lookups, expensive version checks, or blocking operations.

## 4. Supported shells

External-tool integrations must explicitly declare which of the five supported shells they support.

| Shell | Integration language or mechanism |
| --- | --- |
| Bash | Bash functions, aliases, completion, and initialization |
| Zsh | Zsh functions, aliases, completion, and initialization |
| Fish | Fish functions, abbreviations, completions, and initialization |
| PowerShell 7+ | PowerShell functions, aliases, argument completers, and initialization |
| Nushell | Nushell commands, aliases, completions, and environment configuration |

An integration implemented for one shell must not be assumed to work in another.

Shell-specific integration code must use the target shell's native syntax and documented interfaces.

## 5. External-tool integration model

Each integration should follow a consistent logical lifecycle.

```mermaid
flowchart TD
    A["Shell startup"] --> B["Check execution context"]
    B --> C{"Integration enabled?"}
    C -->|No| Z["Skip integration"]
    C -->|Yes| D["Discover executable"]
    D --> E{"Executable available?"}
    E -->|No| Z
    E -->|Yes| F["Check required capability"]
    F --> G{"Capability supported?"}
    G -->|No| Z
    G -->|Yes| H["Load shell integration"]
    H --> I["Register optional features"]
    I --> J["Integration available"]
```

The lifecycle must not perform installation, updates, downloads, or native configuration deployment.

### 5.1 Integration stages

| Stage | Responsibility |
| --- | --- |
| Execution-context detection | Determine whether the shell is interactive or operating in another supported context |
| Enablement check | Determine whether the integration is enabled |
| Executable discovery | Locate the required executable using normal command resolution |
| Capability detection | Verify required functionality and compatibility |
| Initialization | Load the supported shell integration |
| Feature registration | Register approved functions, aliases, completions, or prompt features |
| Failure handling | Skip unavailable functionality without disrupting startup |

An integration may omit stages that are not relevant to its documented interface.

## 6. Integration contract

Every external-tool integration must define its requirements before implementation.

### 6.1 Required metadata

An integration specification must identify:

| Field | Description |
| --- | --- |
| Integration ID | Stable, unique integration identifier |
| Tool name | External executable or application name |
| Purpose | Reason for integrating the tool |
| Supported shells | Shells that receive the integration |
| Supported platforms | Operating systems and environments where it is supported |
| Executable requirements | Required executable names and discovery expectations |
| Version requirements | Minimum, maximum, or tested versions where applicable |
| Required capabilities | Features necessary for the integration |
| Initialization method | Documented shell integration mechanism |
| Optional features | Completions, aliases, functions, prompt support, or other features |
| Configuration ownership | Owner of the tool's native configuration |
| Failure behavior | Expected behavior when requirements are not met |
| Validation method | Tests used to verify the integration |

### 6.2 Integration requirements

An integration must:

- Use documented interfaces.
- Verify required executables before invoking them.
- Avoid assuming installation locations.
- Respect the active shell and platform.
- Avoid changing unrelated shell behavior.
- Avoid overwriting user-owned configuration.
- Avoid network access during startup.
- Avoid installation or update operations.
- Fail without interrupting unrelated initialization.
- Document its dependencies and limitations.

## 7. Executable discovery

### 7.1 Discovery mechanism

Shell Config should use native command-resolution mechanisms.

It must not assume that every executable is installed in a common directory.

Examples of native discovery mechanisms include:

| Shell | Discovery mechanism |
| --- | --- |
| Bash | `command -v` |
| Zsh | `command -v` or native command lookup |
| Fish | `type -q` |
| PowerShell | `Get-Command` |
| Nushell | Native command resolution |

The implementation must distinguish between executable availability and successful integration.

### 7.2 PATH considerations

Executable discovery depends on the active environment.

Integrations must account for:

- Platform-specific executable names.
- `PATH` ordering.
- User-level installation locations.
- System-level installation locations.
- Windows executable extensions.
- WSL and MSYS2 environment differences.
- Changes to `PATH` made by earlier initialization stages.

Shell Config must not modify `PATH` solely to compensate for an undocumented or incorrect tool installation.

`PATH` construction and ownership are defined in [Configuration Contract](./configuration-contract.md).

### 7.3 Discovery failures

When an executable cannot be found:

- Skip the affected integration.
- Preserve normal shell startup.
- Avoid repeated discovery attempts during the same initialization.
- Do not install or download the missing tool.
- Provide diagnostics only when explicitly requested or when a failure requires actionable reporting.

## 8. Version and capability detection

### 8.1 Version checks

Version checks must be introduced only when the integration depends on version-specific behavior.

Shell Config should not execute every external tool's version command during every startup without a demonstrated requirement.

Where version detection is necessary:

- Use a documented version interface.
- Handle unexpected output.
- Avoid assuming a particular version format.
- Compare versions using a reliable method.
- Define behavior for unsupported versions.

### 8.2 Capability checks

Capability checks are preferable when a tool exposes a stable way to detect a specific feature.

An integration should verify the functionality it actually needs rather than relying only on an arbitrary version threshold.

### 8.3 Compatibility policy

Every integration must declare its compatibility status.

| Status | Meaning |
| --- | --- |
| Supported | The integration has been implemented and validated for the declared environment |
| Partially supported | Some features or environments are unavailable or unvalidated |
| Unsupported | The integration is intentionally unavailable for the declared environment |
| Pending validation | Compatibility has not yet been established |

A tool's upstream support for a shell does not automatically establish HETFS integration support.

## 9. Shell-specific integration

External tools must use the native integration mechanisms of each supported shell.

### 9.1 Bash

Potential integration mechanisms include:

- Shell functions.
- Aliases.
- Completion scripts.
- Documented initialization commands.
- Interactive-only initialization.

**Requirements:**

- Keep interactive integrations out of non-interactive startup.
- Avoid unconditional external command execution.
- Respect existing user-defined functions and aliases.
- Avoid modifying global shell behavior without an explicit decision.
- Preserve compatibility with supported Bash environments.

Reference: [GNU Bash Manual](https://www.gnu.org/software/bash/manual/)

### 9.2 Zsh

Potential integration mechanisms include:

- Shell functions.
- Aliases.
- Completion system integration.
- Documented initialization commands.
- Zsh-specific hooks.

**Requirements:**

- Respect native Zsh startup ordering.
- Avoid unnecessary repeated completion initialization.
- Preserve user-defined functions and aliases.
- Avoid Bash-specific integration scripts.
- Use Zsh-native behavior where available.

Reference: [Zsh Documentation](https://zsh.sourceforge.io/Doc/)

### 9.3 Fish

Potential integration mechanisms include:

- Fish functions.
- Abbreviations.
- Completions.
- Event handlers.
- Documented initialization commands.

**Requirements:**

- Use native Fish syntax.
- Avoid POSIX shell syntax where Fish-specific behavior is required.
- Respect Fish variable scopes.
- Keep interactive-only behavior out of contexts where it is not appropriate.
- Avoid duplicate event handlers and repeated registration.

Reference: [Fish Documentation](https://fishshell.com/docs/current/)

### 9.4 PowerShell 7+

Potential integration mechanisms include:

- Functions.
- Aliases.
- Argument completers.
- Documented initialization commands.
- PowerShell-native command discovery.

**Requirements:**

- Use PowerShell 7+ syntax and APIs.
- Avoid Windows PowerShell 5.1 compatibility assumptions.
- Avoid writing directly to profile files.
- Avoid unexpected pipeline output.
- Preserve native command discovery and execution behavior.

Reference: [PowerShell Documentation](https://learn.microsoft.com/powershell/)

### 9.5 Nushell

Potential integration mechanisms include:

- Custom commands.
- Aliases.
- Environment configuration.
- Native completion definitions.
- Documented initialization commands.

**Requirements:**

- Use Nushell-native syntax and data structures.
- Avoid assuming POSIX shell semantics.
- Respect Nushell environment scoping.
- Avoid importing incompatible shell scripts.
- Preserve native command and pipeline behavior.

Reference: [Nushell Documentation](https://www.nushell.sh/book/)

## 10. Optional integration categories

External-tool integrations should be grouped by functionality.

| Category | Description | Examples |
| --- | --- | --- |
| Command-line utilities | Improve common command-line workflows | `bat`, `eza`, `fd`, `ripgrep` |
| Navigation | Improve directory navigation | `zoxide` |
| Interactive selection | Provide interactive search and selection | `fzf` |
| Environment management | Load project-specific environment variables | `direnv` |
| Prompt integration | Provide a configurable shell prompt | `starship` |
| Terminal file management | Provide interactive file management | `yazi` |

These examples describe potential integration categories. They do not establish approved dependencies, required tools, installation requirements, or a commitment to implement every integration.

No external CLI tool becomes an approved dependency merely because it appears in this document.

## 11. Native configuration ownership

External tools frequently provide their own configuration systems.

Examples include:

- Configuration files.
- Theme definitions.
- Key bindings.
- Plugin settings.
- Environment variables.
- Application-specific completion definitions.

Shell Config must not become the source of truth for these native configurations.

### 11.1 Ownership rules

- Shell Config owns only the shell-side integration.
- Tool-native configuration remains outside Shell Config.
- Shell Config must not independently deploy competing copies of native tool configurations.
- Tool installation and updates remain outside the project.
- Shell Config must not overwrite user-owned configuration.
- Integration code must not silently create competing configuration files.

### 11.2 Configuration discovery

When an external tool requires a configuration path, Shell Config should use the tool's documented configuration discovery mechanism.

It must not invent configuration paths or environment variables.

Any integration that requires a custom configuration path must document:

- Why the override is necessary.
- Who owns the configuration.
- Whether the override is optional.
- How existing user settings are preserved.

## 12. Command wrappers, aliases, and functions

Shell Config may expose shell-side conveniences when they provide clear value.

### 12.1 Aliases

Aliases should remain:

- Optional where practical.
- Clearly documented.
- Consistent with native shell conventions.
- Free from unexpected argument transformations.

Shell Config must not replace important native commands without an explicit architectural decision.

### 12.2 Functions

Functions are appropriate when an integration requires:

- Argument handling.
- Conditional execution.
- Shell-specific behavior.
- A stable interface around an optional executable.

Functions must preserve meaningful exit codes and command output.

### 12.3 Command precedence

An integration must not silently shadow:

- Existing user functions.
- Existing aliases.
- Native shell commands.
- Commands provided by other installed tools.

Any intentional command replacement must be explicitly documented and validated.

## 13. Completion integration

Shell Config may provide completion integration when the external tool supports a documented completion interface.

**Completion requirements:**

- Use native completion mechanisms.
- Load completion definitions only when appropriate.
- Avoid duplicate registration.
- Avoid unnecessary startup execution.
- Respect existing completion configuration.
- Handle missing completion files or executables gracefully.
- Validate completion behavior independently from executable availability.

Completion support must be declared per shell. Support in one shell does not imply support in the others.

## 14. Prompt integration

Prompt integrations require special consideration because prompt initialization can execute during interactive shell startup and command execution.

**Requirements:**

- Initialize only in supported interactive contexts.
- Use the tool's documented shell integration.
- Avoid duplicate initialization.
- Preserve user-selected prompt configuration.
- Avoid writing directly to native tool configuration files.
- Prevent unexpected output during startup.
- Avoid expensive operations on every prompt refresh.

Prompt integration must not make Shell Config responsible for the prompt application's native configuration.

## 15. Loading and performance

### 15.1 Startup behavior

External integrations must not introduce unnecessary startup overhead.

The implementation should:

- Avoid repeated executable discovery.
- Avoid unnecessary subprocesses.
- Avoid repeated version checks.
- Avoid loading unrelated integration modules.
- Prefer lightweight capability checks.
- Use lazy loading where it provides measurable value.
- Keep non-interactive initialization minimal.

### 15.2 Initialization isolation

Each integration should be independently loadable.

A failure in one integration must not prevent other integrations from initializing.

An integration must not change the state of unrelated modules.

### 15.3 Output hygiene

Shell initialization must not emit unexpected output.

Integrations must avoid:

- Startup banners.
- Unrequested informational messages.
- Debug output.
- Progress indicators.
- Unhandled errors.
- Unintended pipeline output in PowerShell.

Diagnostics should be available through an explicit troubleshooting mechanism.

## 16. Security requirements

External-tool integration must follow a conservative security model.

Shell Config must not:

- Download executable code during startup.
- Execute remote scripts.
- Install or update external tools.
- Disable executable validation.
- Execute commands from untrusted configuration paths.
- Expose secrets through diagnostic output.
- Modify system-wide configuration.
- Require administrator privileges for ordinary initialization.

Integration scripts must use trusted executable resolution and avoid unsafe command construction.

External tools must be treated as independent executable dependencies, not trusted merely because they are optional.

## 17. Platform compatibility

Integration support must account for platform-specific behavior.

| Environment | Integration considerations |
| --- | --- |
| Linux | Native executable resolution, permissions, and shell-specific integration files |
| macOS | System and user installation paths, executable resolution, and shell startup behavior |
| Windows | Executable extensions, PowerShell command discovery, and native process behavior |
| WSL | Linux shell behavior combined with Windows interoperability and `PATH` considerations |
| MSYS2 | POSIX compatibility environment and its own executable resolution behavior |
| Git Bash | Bash compatibility and Windows executable interoperability |

These environments must not be treated as interchangeable.

Each integration must declare the environments in which it has been tested.

## 18. Validation and testing

External-tool integrations require independent validation.

### 18.1 Static validation

Validate shell-specific source files with the appropriate native parser or syntax checker.

| Shell | Validation command |
| --- | --- |
| Bash | `bash -n` |
| Zsh | `zsh -n` |
| Fish | `fish --no-execute` |
| PowerShell | Native PowerShell parser validation |
| Nushell | Native Nushell parser validation |

The CI environment must provide the corresponding shell runtime.

### 18.2 Integration validation

Each integration should test:

- Executable available and compatible.
- Executable unavailable.
- Executable available but incompatible.
- Integration explicitly disabled.
- Non-interactive shell execution.
- Interactive shell initialization.
- Existing user-defined command conflicts.
- Missing optional completion support.
- Repeated initialization.
- Failure isolation.

### 18.3 Regression testing

Tests must confirm that:

- Native shell commands remain available.
- Unrelated integrations continue working.
- Startup does not perform installation or network operations.
- Existing user configuration remains unchanged.
- Missing optional tools do not break shell startup.
- Initialization remains idempotent.

### 18.4 Test isolation

Integration tests must not modify the developer's real shell configuration or user-owned tool settings.

Use temporary test environments and controlled executable fixtures where practical.

## 19. Diagnostics

Shell Config should provide a consistent way to inspect integration status.

Diagnostics should be able to report:

- Integration identifier.
- Supported shell.
- Detected platform.
- Executable availability.
- Detected executable path, where appropriate.
- Version information when required.
- Required capability status.
- Initialization status.
- Compatibility status.
- Failure reason.

Diagnostics must not expose secrets or unnecessary environment data.

Normal shell startup should remain quiet unless the user explicitly enables diagnostic output.

## 20. Architectural constraints

The following constraints are mandatory:

1. External tools remain optional by default.
2. Shell Config does not install or update tools.
3. Native tool configuration remains outside Shell Config ownership.
4. Integrations support only explicitly declared shells and platforms.
5. Executable discovery uses native shell mechanisms.
6. Missing optional tools must not break startup.
7. Integrations must not introduce unexpected startup output.
8. No tool is an approved dependency solely because it is listed as an example.
9. Integrations must use documented shell interfaces.
10. All integrations must be independently validated.
11. Each integration must preserve unrelated shell functionality.
12. Shell Config remains focused on Bash, Zsh, Fish, PowerShell 7+, and Nushell.

## 21. Open architectural decisions

The following decisions remain open and must be resolved before the corresponding implementation begins.

| Decision | Current position |
| --- | --- |
| External-tool dependency baseline | Not established |
| Required external tools | None established |
| Approved optional integrations | Pending evaluation |
| Minimum supported tool versions | Defined per integration when justified |
| Integration enablement mechanism | Pending implementation design |
| Integration diagnostics interface | Pending implementation design |
| Completion strategy | Native shell mechanisms preferred |
| Prompt integration strategy | Optional and user-configuration-aware |
| Lazy-loading strategy | Evaluate per integration |
| Integration module layout | Pending repository structure design |

These decisions must not be silently resolved through implementation assumptions.

## 22. Acceptance criteria

This architecture document is satisfied when:

- [ ] All five supported shells have defined integration boundaries.
- [ ] External-tool installation and updates remain outside Shell Config.
- [ ] Native tool configuration ownership is explicit.
- [ ] Executable discovery uses native shell mechanisms.
- [ ] Capability detection is required where integration behavior depends on it.
- [ ] Missing optional tools are handled gracefully.
- [ ] Integration failures are isolated.
- [ ] Shell startup remains lightweight and quiet.
- [ ] Completion and prompt integrations follow shell-native mechanisms.
- [ ] User-owned configuration is preserved.
- [ ] Platform-specific behavior is documented.
- [ ] Testing and diagnostics requirements are defined.
- [ ] No external tool is treated as an approved dependency without an explicit decision.

## 23. References

- [GNU Bash Manual](https://www.gnu.org/software/bash/manual/)
- [Zsh Documentation](https://zsh.sourceforge.io/Doc/)
- [Fish Documentation](https://fishshell.com/docs/current/)
- [PowerShell Documentation](https://learn.microsoft.com/powershell/)
- [Nushell Documentation](https://www.nushell.sh/book/)

## 24. Related Architecture Documents

- [Architecture Overview](./overview.md)
- [Architecture](./architecture.md)
- [Shell and Platform Support](./shell-and-platform-support.md)
- [Configuration Contract](./configuration-contract.md)
- [Repository Boundaries](./repository-boundaries.md)
- [Module Design](./module-design.md)
- [Startup Lifecycle](./startup-lifecycle.md)

---

<div align="center">

Same workflow. Same muscle memory. Any OS.

HETFS LTD. — Code for a Brighter Future

</div>
