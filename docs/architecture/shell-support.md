# Shell and Platform Support

<div align="center">

Five shells. Multiple platforms. One consistent support policy.

</div>

---

## 1. Purpose

This document defines the shell compatibility and platform support policy for HETFS Shell Config.

It establishes:

- Officially supported shells.
- Operating system compatibility expectations.
- Shell version requirements.
- Platform-specific considerations.
- Compatibility classification.
- Validation requirements.
- Support lifecycle and deprecation policy.

The project officially supports five shells:

1. Bash
2. Fish
3. Nushell
4. PowerShell 7+
5. Zsh

Each shell must retain its native configuration model and platform-specific behavior.

## 2. Support Philosophy

HETFS Shell Config follows a capability-based compatibility model.

Compatibility is determined by the availability of the required shell, supported shell versions, operating system capabilities, and successful validation.

The project does not assume that every shell supports every operating system or that equivalent functionality behaves identically across platforms.

The following principles govern compatibility:

- **Native compatibility:** Use the native capabilities of each shell.
- **Explicit support:** Document supported shell versions and operating systems.
- **Capability detection:** Check required features and executables before using them.
- **Graceful degradation:** Optional functionality must not break core shell initialization.
- **Evidence-based support:** Compatibility claims must be backed by validation.
- **Independent compatibility:** Each shell and platform combination must be evaluated separately.

## 3. Official Shell Support

The following shells define the official scope of the project.

| Shell | Official scope | Minimum version policy |
| --- | --- | --- |
| [Bash](https://www.gnu.org/software/bash/) | Native Bash configuration | To be established |
| [Fish](https://fishshell.com/) | Native Fish configuration | To be established |
| [Nushell](https://www.nushell.sh/) | Native Nushell configuration | To be established |
| [PowerShell](https://github.com/PowerShell/PowerShell) | PowerShell configuration | PowerShell 7+ |
| [Zsh](https://www.zsh.org/) | Native Zsh configuration | To be established |

PowerShell 5.1 is outside the project's compatibility scope.

Minimum versions for Bash, Fish, Nushell, and Zsh must be established through implementation requirements and CI validation before a stable support commitment is made.

## 4. Operating System Support

The project targets three operating system families:

- Linux
- macOS
- Windows

Support depends on the availability of the selected shell and its required capabilities.

### 4.1 Platform compatibility matrix

The following matrix defines the intended compatibility scope, not a declaration that every combination has already been validated.

| Shell | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Bash | Target | Target | Environment-dependent |
| Fish | Target | Target | Target |
| Nushell | Target | Target | Target |
| PowerShell 7+ | Target | Target | Target |
| Zsh | Target | Target | Environment-dependent |

Platform notes:

- Bash is generally available on Linux and can be installed on macOS. Windows support depends on the environment, such as WSL or another compatible Bash distribution.
- Fish supports Linux, macOS, and Windows environments where a compatible installation is available.
- Nushell provides cross-platform support, subject to its published release compatibility.
- PowerShell 7+ is cross-platform and must be tested independently on each operating system.
- Zsh is commonly available on Linux and macOS. Windows support depends on an environment that provides a compatible Zsh installation, such as WSL or MSYS2.

The project must distinguish native operating system support from compatibility through a subsystem, compatibility layer, or virtualized environment.

### 4.2 Windows environments

Windows requires additional compatibility considerations.

Shell availability may depend on:

- Windows-native installations.
- Windows Subsystem for Linux (WSL).
- MSYS2.
- Git Bash.
- Other compatible environments.

These environments must not be treated as interchangeable.

Configuration must identify the actual execution environment before applying platform-specific behavior.

For example, a Bash session running inside WSL must not automatically be treated as a native Windows Bash installation.

### 4.3 Linux distributions

Linux configurations must avoid unnecessary distribution-specific assumptions.

The implementation should rely on:

- Shell-native capabilities.
- Standard environment interfaces.
- Runtime executable discovery.
- Explicit platform and capability detection.

Distribution-specific behavior must be isolated and documented when required.

### 4.4 macOS environments

macOS configurations must account for differences between system-provided utilities, user-installed tools, and shell installations.

The implementation must not assume that:

- The system shell is the configured interactive shell.
- Every optional utility is available.
- Executable locations are identical across installation methods.
- User configuration directories have identical contents.

## 5. Shell-Specific Compatibility Requirements

Each shell has distinct configuration and initialization behavior.

### 5.1 Bash

**Official scope:** Native Bash configuration.

**Compatibility considerations:**

- Login and non-login shells.
- Interactive and non-interactive execution.
- Bash startup file precedence.
- Shell options and environment variables.
- Programmable completion.
- History behavior.
- Platform-specific executable discovery.

**Requirements:**

- Preserve native startup behavior.
- Avoid loading interactive-only configuration in non-interactive sessions.
- Check completion dependencies before initialization.
- Avoid assuming that Bash is the default shell.

Reference: [GNU Bash Manual](https://www.gnu.org/software/bash/manual/)

### 5.2 Fish

**Official scope:** Native Fish configuration.

**Compatibility considerations:**

- Fish-native syntax.
- Configuration and function loading.
- Universal variables.
- Event handlers.
- Command completion.
- Interactive startup behavior.
- Platform-specific path handling.

**Requirements:**

- Use native Fish syntax and functionality.
- Do not execute Bash or Zsh configuration directly.
- Avoid introducing unnecessary compatibility wrappers.
- Validate configuration using the Fish parser and runtime.

Reference: [Fish Documentation](https://fishshell.com/docs/current/)

### 5.3 Nushell

**Official scope:** Native Nushell configuration.

**Compatibility considerations:**

- Nushell configuration and environment files.
- Structured data handling.
- Native pipeline semantics.
- Environment variable behavior.
- Command discovery.
- Interactive configuration.
- External command integration.

**Requirements:**

- Use native Nushell syntax.
- Preserve structured pipeline behavior.
- Avoid assuming POSIX shell semantics.
- Validate configuration using the Nushell runtime.

Reference: [Nushell Documentation](https://www.nushell.sh/book/)

### 5.4 PowerShell

**Official scope:** PowerShell 7+.

**Compatibility considerations:**

- PowerShell profile scopes.
- Native module loading.
- Command discovery.
- Environment variables.
- Windows, Linux, and macOS differences.
- PowerShell-specific path conventions.
- Execution policy and platform-specific security behavior.

**Requirements:**

- Support PowerShell 7 and later within the declared compatibility range.
- Do not introduce Windows PowerShell 5.1 compatibility requirements.
- Use native PowerShell mechanisms.
- Avoid assuming that Windows-specific commands are available on Unix-like systems.
- Keep dedicated profile management responsibilities with the `powershell-profile` repository.

Reference: [PowerShell Documentation](https://learn.microsoft.com/powershell/)

### 5.5 Zsh

**Official scope:** Native Zsh configuration.

**Compatibility considerations:**

- Login and interactive startup behavior.
- Zsh startup file precedence.
- Completion initialization.
- Widgets and key bindings.
- Shell options.
- Prompt configuration.
- Platform-specific executable discovery.

**Requirements:**

- Preserve native Zsh startup behavior.
- Avoid loading Bash-specific configuration.
- Initialize completion only when its prerequisites are available.
- Keep shell-specific behavior independent of Bash compatibility.

Reference: [Zsh Documentation](https://zsh.sourceforge.io/Doc/)

## 6. Compatibility Classification

Every supported shell and platform combination must have an explicit compatibility status.

The project uses three classifications.

### 6.1 Supported

A combination is **Supported** when:

- The shell is available in the target environment.
- The declared minimum version is satisfied.
- Required configuration components pass validation.
- Relevant startup and integration tests pass.
- Known limitations are documented.

Supported combinations may be included in the project's stable compatibility claims.

### 6.2 Partially supported

A combination is **Partially Supported** when:

- Core configuration works.
- Some optional features are unavailable or unvalidated.
- Platform-specific limitations remain.
- The environment requires additional setup.

Limitations must be documented clearly.

### 6.3 Unsupported

A combination is **Unsupported** when:

- The shell or required runtime is unavailable.
- The configuration depends on unsupported capabilities.
- Critical validation fails.
- The environment falls outside the documented compatibility scope.

Unsupported environments must not be presented as validated targets.

## 7. Shell and Platform Compatibility Matrix

The repository must maintain an evidence-based compatibility matrix.

The initial matrix below records the intended targets and their validation status.

| Shell | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Bash | Pending validation | Pending validation | Environment-dependent |
| Fish | Pending validation | Pending validation | Pending validation |
| Nushell | Pending validation | Pending validation | Pending validation |
| PowerShell 7+ | Pending validation | Pending validation | Pending validation |
| Zsh | Pending validation | Pending validation | Environment-dependent |

The status of a target must be updated only after the corresponding validation requirements have been satisfied.

Environment-dependent targets require an explicitly documented environment, such as WSL or MSYS2.

## 8. External Tool Compatibility

External tools are optional dependencies.

Their availability does not determine whether the underlying shell configuration is supported.

Each integration must define its own compatibility requirements.

### 8.1 Integration requirements

An external integration must document:

- Supported shells.
- Supported operating systems.
- Minimum tool version, where required.
- Executable discovery behavior.
- Initialization mechanism.
- Required capabilities.
- Configuration ownership.
- Failure behavior.
- Validation coverage.

### 8.2 Missing dependencies

When an optional executable is unavailable:

- Skip the corresponding integration.
- Preserve normal shell startup.
- Avoid attempting automatic installation.
- Avoid producing unnecessary startup errors.

### 8.3 Version compatibility

The project must not assume that the latest version of an external tool is compatible with every supported shell or platform.

Version requirements must be based on documented capabilities and tested behavior.

## 9. Validation Strategy

Compatibility must be established through automated and environment-specific testing.

### 9.1 Syntax validation

Each shell configuration must pass its native syntax validation.

| Shell | Validation mechanism |
| --- | --- |
| Bash | `bash -n` |
| Fish | `fish --no-execute` |
| Nushell | Native Nushell parser and runtime validation |
| PowerShell | PowerShell parser validation |
| Zsh | `zsh -n` |

Static syntax validation does not replace runtime testing.

### 9.2 Runtime validation

Runtime tests must verify:

- Configuration loading.
- Startup behavior.
- Environment initialization.
- Module isolation.
- Optional integration handling.
- Error handling.
- Preservation of existing environment values.

### 9.3 Platform validation

Platform tests must verify actual behavior in the target environment.

A successful test on Linux does not establish macOS or Windows compatibility.

### 9.4 Optional integration validation

Integration tests must cover:

- Available executable.
- Missing executable.
- Unsupported version.
- Initialization failure.
- Normal shell operation without the integration.

## 10. Continuous Integration Requirements

Continuous integration should validate supported shell and platform combinations independently.

The CI strategy should:

- Run shell-specific syntax checks.
- Execute configuration tests.
- Validate supported shell versions.
- Test relevant operating system combinations.
- Detect regressions in startup behavior.
- Report unsupported or unavailable environments explicitly.

The CI matrix should grow according to documented compatibility commitments rather than attempting to test every theoretical combination.

A passing CI workflow must not imply support for environments that were not tested.

## 11. Version Support Policy

The project must maintain explicit minimum shell versions.

### 11.1 Minimum version declarations

Each shell must have a documented minimum supported version.

The version policy must consider:

- Required native features.
- Security maintenance.
- Upstream support status.
- Available CI environments.
- Compatibility with optional integrations.

### 11.2 Version upgrades

Raising a minimum version requires:

1. Identifying the feature or maintenance reason.
2. Evaluating affected configurations.
3. Updating compatibility documentation.
4. Updating validation environments.
5. Documenting migration requirements.
6. Communicating breaking changes where applicable.

### 11.3 Deprecated versions

A shell version approaching end of support should be reviewed before removal.

Deprecation must be documented and communicated before the compatibility commitment changes.

## 12. Compatibility and Failure Handling

Configuration must distinguish between required and optional capabilities.

| Condition | Expected behavior |
| --- | --- |
| Unsupported shell version | Report incompatibility and avoid unsupported initialization |
| Missing optional executable | Skip the integration |
| Missing required capability | Disable the affected component and report the limitation |
| Optional integration failure | Continue normal shell initialization |
| Invalid core configuration | Report the configuration error |
| Unsupported platform feature | Skip the affected platform-specific behavior |
| Missing optional configuration file | Continue with available configuration |

Failure handling must be consistent with the component's documented responsibility.

## 13. Support Lifecycle

Compatibility commitments must remain maintainable over time.

The project should review:

- Upstream shell releases.
- Security updates.
- Deprecated shell features.
- Operating system changes.
- External tool compatibility.
- CI coverage.
- Reported regressions.

A compatibility target may change status when its validation evidence or upstream support situation changes.

Changes must be documented rather than silently removing support.

## 14. Future Compatibility Decisions

The following decisions remain open until implementation and CI validation establish reliable requirements:

- Minimum supported Bash version.
- Minimum supported Fish version.
- Minimum supported Nushell version.
- Minimum supported Zsh version.
- Exact Windows environments for Bash and Zsh.
- Minimum supported versions for optional integrations.
- Final CI operating system and shell version matrix.
- Stable support guarantees for each combination.

These decisions must be recorded before a stable compatibility commitment is published.

## 15. Acceptance Criteria

This document is accepted when:

- All five official shells are documented.
- PowerShell 7+ is explicitly established as the PowerShell compatibility boundary.
- Linux, macOS, and Windows support expectations are defined.
- Native and subsystem-based environments are distinguished.
- Shell-specific compatibility requirements are documented.
- Supported, Partially Supported, and Unsupported classifications are defined.
- The compatibility matrix records validation status.
- Syntax and runtime validation requirements are established.
- External tool compatibility is treated independently.
- Version upgrades and deprecation follow a documented process.

---

<div align="center">

HETFS LTD. — Code for a Brighter Future

</div>
