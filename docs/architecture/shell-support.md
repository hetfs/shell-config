Shell and Platform Support

<div align="center">Five shells. Multiple platforms. One consistent support policy.

</div>---

Project: HETFS Shell Config
Document: Shell and Platform Support
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

1. Purpose

This document defines the shell compatibility and platform support policy for HETFS Shell Config.

It establishes:

- Officially supported shells.
- Operating system compatibility expectations.
- Shell version requirements.
- Platform-specific considerations.
- Compatibility classifications.
- Validation requirements.
- Support lifecycle and deprecation policy.

The project officially supports five shells:

1. Bash
2. Fish
3. Nushell
4. PowerShell 7+
5. Zsh

Each shell must retain its native configuration model and platform-specific behavior.

This document defines intended compatibility targets. A target must not be described as validated or supported until the required validation evidence is available.

2. Support Philosophy

HETFS Shell Config follows a capability-based compatibility model.

Compatibility is determined by the availability of the required shell, supported shell versions, operating system capabilities, and successful validation.

The project does not assume that every shell supports every operating system or that equivalent functionality behaves identically across platforms.

The following principles govern compatibility:

- Native compatibility: Use the native capabilities of each shell.
- Explicit support: Document supported shell versions and operating systems.
- Capability detection: Check required features and executables before using them.
- Graceful degradation: Optional functionality must not break core shell initialization.
- Evidence-based support: Compatibility claims must be backed by validation.
- Independent compatibility: Each shell and platform combination must be evaluated separately.
- Clear environment boundaries: Native operating system installations and compatibility environments must be identified separately.

3. Official Shell Support

The following shells define the official scope of the project.

Shell| Official scope| Minimum version policy
"Bash" (https://www.gnu.org/software/bash/)| Native Bash configuration| To be established
"Fish" (https://fishshell.com/)| Native Fish configuration| To be established
"Nushell" (https://www.nushell.sh/)| Native Nushell configuration| To be established
"PowerShell 7+" (https://github.com/PowerShell/PowerShell)| Native PowerShell configuration| PowerShell 7+
"Zsh" (https://www.zsh.org/)| Native Zsh configuration| To be established

PowerShell 5.1 is outside the project's compatibility scope.

Minimum versions for Bash, Fish, Nushell, and Zsh must be established through implementation requirements and CI validation before a stable support commitment is made.

3.1 Version policy

Each shell must have an explicit minimum supported version before its configuration implementation is considered stable.

The minimum version must account for:

- Native features used by the configuration.
- Syntax and runtime compatibility.
- Security maintenance.
- Upstream support status.
- Available validation environments.
- Compatibility with required integrations.

The project must not introduce version requirements based only on the latest available release.

4. Operating System Support

The project targets three operating system families:

- Linux
- macOS
- Windows

Support depends on the availability of the selected shell and its required capabilities.

4.1 Platform compatibility matrix

The following matrix defines intended compatibility targets, not verified support.

Shell| Linux| macOS| Windows
Bash| Target| Target| Environment-dependent
Fish| Target| Target| Environment-dependent
Nushell| Target| Target| Target
PowerShell 7+| Target| Target| Target
Zsh| Target| Target| Environment-dependent

Platform notes:

- Bash is generally available on Linux and can be installed on macOS. Windows support depends on an environment that provides a compatible Bash installation.
- Fish supports Linux and macOS. Windows support depends on a compatible environment and must be validated separately.
- Nushell provides cross-platform support, subject to its published release compatibility.
- PowerShell 7+ is cross-platform and must be tested independently on each operating system.
- Zsh is commonly available on Linux and macOS. Windows support depends on an environment that provides a compatible Zsh installation.

The project must distinguish native operating system support from compatibility through a subsystem, compatibility layer, or virtualized environment.

4.2 Windows environments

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

Each environment must have its own validation evidence before it is included in a support commitment.

4.3 Linux distributions

Linux configurations must avoid unnecessary distribution-specific assumptions.

The implementation should rely on:

- Shell-native capabilities.
- Standard environment interfaces.
- Runtime executable discovery.
- Explicit platform and capability detection.

Distribution-specific behavior must be isolated and documented when required.

A successful test on one Linux distribution does not automatically establish compatibility with every distribution.

4.4 macOS environments

macOS configurations must account for differences between system-provided utilities, user-installed tools, and shell installations.

The implementation must not assume that:

- The system shell is the configured interactive shell.
- Every optional utility is available.
- Executable locations are identical across installation methods.
- User configuration directories have identical contents.
- The system-provided shell version satisfies the project's minimum version.

5. Shell-Specific Compatibility Requirements

Each shell has distinct configuration and initialization behavior.

5.1 Bash

Official scope: Native Bash configuration.

Compatibility considerations:

- Login and non-login shells.
- Interactive and non-interactive execution.
- Bash startup file precedence.
- Shell options and environment variables.
- Programmable completion.
- History behavior.
- Platform-specific executable discovery.

Requirements:

- Preserve native startup behavior.
- Avoid loading interactive-only configuration in non-interactive sessions.
- Check completion dependencies before initialization.
- Avoid assuming that Bash is the default shell.
- Validate startup behavior against the declared minimum version.

Reference: "GNU Bash Manual" (https://www.gnu.org/software/bash/manual/)

5.2 Fish

Official scope: Native Fish configuration.

Compatibility considerations:

- Fish-native syntax.
- Configuration and function loading.
- Universal variables.
- Event handlers.
- Command completion.
- Interactive startup behavior.
- Platform-specific path handling.

Requirements:

- Use native Fish syntax and functionality.
- Do not execute Bash or Zsh configuration directly.
- Avoid introducing unnecessary compatibility wrappers.
- Validate configuration using the Fish parser and runtime.
- Account for platform-specific configuration directories.

Reference: "Fish Documentation" (https://fishshell.com/docs/current/)

5.3 Nushell

Official scope: Native Nushell configuration.

Compatibility considerations:

- Nushell configuration and environment files.
- Structured data handling.
- Native pipeline semantics.
- Environment variable behavior.
- Command discovery.
- Interactive configuration.
- External command integration.

Requirements:

- Use native Nushell syntax.
- Preserve structured pipeline behavior.
- Avoid assuming POSIX shell semantics.
- Validate configuration using the Nushell parser and runtime.
- Document version-specific features used by the configuration.

Reference: "Nushell Documentation" (https://www.nushell.sh/book/)

5.4 PowerShell

Official scope: PowerShell 7+.

Compatibility considerations:

- PowerShell profile scopes.
- Native module loading.
- Command discovery.
- Environment variables.
- Windows, Linux, and macOS differences.
- PowerShell-specific path conventions.
- Execution policy and platform-specific security behavior.

Requirements:

- Support PowerShell 7 and later within the declared compatibility range.
- Do not introduce Windows PowerShell 5.1 compatibility requirements.
- Use native PowerShell mechanisms.
- Avoid assuming that Windows-specific commands are available on Unix-like systems.
- Keep dedicated PowerShell profile management with the "pwsh-config" project.
- Avoid introducing a competing profile lifecycle or deployment mechanism.

Reference: "PowerShell Documentation" (https://learn.microsoft.com/powershell/)

5.5 Zsh

Official scope: Native Zsh configuration.

Compatibility considerations:

- Login and interactive startup behavior.
- Zsh startup file precedence.
- Completion initialization.
- Widgets and key bindings.
- Shell options.
- Prompt configuration.
- Platform-specific executable discovery.

Requirements:

- Preserve native Zsh startup behavior.
- Avoid loading Bash-specific configuration.
- Initialize completion only when its prerequisites are available.
- Keep shell-specific behavior independent of Bash compatibility.
- Validate startup behavior against the declared minimum version.

Reference: "Zsh Documentation" (https://zsh.sourceforge.io/Doc/)

6. Compatibility Classification

Every supported shell and platform combination must have an explicit compatibility status.

The project uses three classifications.

6.1 Supported

A combination is Supported when:

- The shell is available in the target environment.
- The declared minimum version is satisfied.
- Required configuration components pass validation.
- Relevant startup and integration tests pass.
- Known limitations are documented.
- The environment is represented in the project's validation strategy.

Supported combinations may be included in the project's stable compatibility claims.

6.2 Partially supported

A combination is Partially Supported when:

- Core configuration works.
- Some optional features are unavailable or unvalidated.
- Platform-specific limitations remain.
- The environment requires additional setup.
- Some validation requirements remain incomplete.

Limitations must be documented clearly.

6.3 Unsupported

A combination is Unsupported when:

- The shell or required runtime is unavailable.
- The configuration depends on unsupported capabilities.
- Critical validation fails.
- The environment falls outside the documented compatibility scope.

Unsupported environments must not be presented as validated targets.

6.4 Pending validation

A combination is Pending Validation when it is an intended target but has not completed the required validation.

Pending validation is a tracking status, not a support classification.

It must not be presented as equivalent to Supported or Partially Supported.

7. Shell and Platform Compatibility Matrix

The repository must maintain an evidence-based compatibility matrix.

The initial matrix below records intended targets and their validation status.

Shell| Linux| macOS| Windows
Bash| Pending validation| Pending validation| Environment-dependent
Fish| Pending validation| Pending validation| Environment-dependent
Nushell| Pending validation| Pending validation| Pending validation
PowerShell 7+| Pending validation| Pending validation| Pending validation
Zsh| Pending validation| Pending validation| Environment-dependent

The status of a target must be updated only after the corresponding validation requirements have been satisfied.

Environment-dependent targets require an explicitly documented environment, such as WSL or MSYS2.

The matrix should identify the following details when validation results become available:

- Operating system and version.
- Shell and version.
- Execution environment.
- Validation workflow or test suite.
- Validation result.
- Known limitations.
- Date of the most recent successful validation.

8. External Tool Compatibility

External tools are optional dependencies.

Their availability does not determine whether the underlying shell configuration is supported.

Each integration must define its own compatibility requirements.

8.1 Integration requirements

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

8.2 Missing dependencies

When an optional executable is unavailable:

- Skip the corresponding integration.
- Preserve normal shell startup.
- Avoid attempting automatic installation.
- Avoid producing unnecessary startup errors.

8.3 Version compatibility

The project must not assume that the latest version of an external tool is compatible with every supported shell or platform.

Version requirements must be based on documented capabilities and tested behavior.

8.4 Integration independence

Optional integrations must remain independent of the underlying shell support commitment.

A missing or incompatible optional tool must not make an otherwise supported shell and platform combination unsupported.

9. Validation Strategy

Compatibility must be established through automated and environment-specific testing.

9.1 Syntax validation

Each shell configuration must pass its native syntax validation.

Shell| Validation mechanism
Bash| "bash -n"
Fish| "fish --no-execute"
Nushell| Native Nushell parser and runtime validation
PowerShell| PowerShell parser validation
Zsh| "zsh -n"

Static syntax validation does not replace runtime testing.

The exact validation command must be confirmed against the declared minimum shell version.

9.2 Runtime validation

Runtime tests must verify:

- Configuration loading.
- Startup behavior.
- Environment initialization.
- Module isolation.
- Optional integration handling.
- Error handling.
- Preservation of existing environment values.
- Expected behavior in interactive and non-interactive contexts.

9.3 Platform validation

Platform tests must verify actual behavior in the target environment.

A successful test on Linux does not establish macOS or Windows compatibility.

Compatibility environments such as WSL and MSYS2 must be tested independently.

9.4 Optional integration validation

Integration tests must cover:

- Available executable.
- Missing executable.
- Unsupported version.
- Initialization failure.
- Normal shell operation without the integration.

9.5 Regression validation

Regression tests must verify that changes do not:

- Break native shell behavior.
- Introduce unexpected environment changes.
- Duplicate "PATH" entries.
- Load interactive features in non-interactive contexts.
- Prevent scripts or automation from running.
- Introduce unnecessary startup dependencies.

10. Continuous Integration Requirements

Continuous integration should validate supported shell and platform combinations independently.

The CI strategy should:

- Run shell-specific syntax checks.
- Execute configuration tests.
- Validate supported shell versions.
- Test relevant operating system combinations.
- Detect regressions in startup behavior.
- Report unsupported or unavailable environments explicitly.
- Preserve test results as evidence for compatibility claims.

The CI matrix should grow according to documented compatibility commitments rather than attempting to test every theoretical combination.

A passing CI workflow must not imply support for environments that were not tested.

10.1 Validation evidence

Each compatibility commitment must be traceable to validation evidence.

Evidence should include:

- Shell name and version.
- Operating system and version.
- Execution environment.
- Test results.
- Known limitations.
- CI workflow or validation reference.

A compatibility claim must be revised when its supporting evidence becomes outdated or invalid.

11. Version Support Policy

The project must maintain explicit minimum shell versions.

11.1 Minimum version declarations

Each shell must have a documented minimum supported version.

The version policy must consider:

- Required native features.
- Security maintenance.
- Upstream support status.
- Available CI environments.
- Compatibility with optional integrations.

11.2 Version upgrades

Raising a minimum version requires:

1. Identifying the feature or maintenance reason.
2. Evaluating affected configurations.
3. Updating compatibility documentation.
4. Updating validation environments.
5. Documenting migration requirements.
6. Communicating breaking changes where applicable.

11.3 Deprecated versions

A shell version approaching end of support should be reviewed before removal.

Deprecation must be documented and communicated before the compatibility commitment changes.

11.4 Unsupported upstream versions

Versions that no longer receive upstream maintenance must be reviewed.

The project may discontinue support when security, compatibility, or maintenance requirements cannot be met.

12. Compatibility and Failure Handling

Configuration must distinguish between required and optional capabilities.

Condition| Expected behavior
Unsupported shell version| Report incompatibility and avoid unsupported initialization
Missing optional executable| Skip the integration
Missing required capability| Disable the affected component and report the limitation
Optional integration failure| Continue normal shell initialization
Invalid core configuration| Report the configuration error
Unsupported platform feature| Skip the affected platform-specific behavior
Missing optional configuration file| Continue with available configuration

Failure handling must be consistent with the component's documented responsibility.

An optional feature failure must not unnecessarily prevent normal shell operation.

13. Support Lifecycle

Compatibility commitments must remain maintainable over time.

The project should review:

- Upstream shell releases.
- Security updates.
- Deprecated shell features.
- Operating system changes.
- External tool compatibility.
- CI coverage.
- Reported regressions.
- Validation evidence.

A compatibility target may change status when its validation evidence or upstream support situation changes.

Changes must be documented rather than silently removing support.

13.1 Support review

Support status should be reviewed when:

- A new major shell version is released.
- A supported version reaches end of maintenance.
- A platform changes its shell distribution or runtime behavior.
- A required native capability is deprecated.
- CI coverage is removed or becomes unreliable.
- A critical compatibility regression is discovered.

13.2 Deprecation process

Deprecating a compatibility target requires:

1. Documenting the reason.
2. Identifying affected shells, platforms, and versions.
3. Assessing migration impact.
4. Updating the compatibility matrix.
5. Communicating the change.
6. Removing obsolete validation only after the deprecation decision is established.

14. Future Compatibility Decisions

The following decisions remain open until implementation and CI validation establish reliable requirements:

- Minimum supported Bash version.
- Minimum supported Fish version.
- Minimum supported Nushell version.
- Minimum supported Zsh version.
- Exact Windows environments for Bash and Zsh.
- Windows validation requirements for Fish.
- Minimum supported versions for optional integrations.
- Final CI operating system and shell version matrix.
- Stable support guarantees for each combination.

These decisions must be recorded before a stable compatibility commitment is published.

15. Acceptance Criteria

This document is accepted when:

- All five official shells are documented.
- PowerShell 7+ is explicitly established as the PowerShell compatibility boundary.
- Linux, macOS, and Windows support expectations are defined.
- Native and subsystem-based environments are distinguished.
- Shell-specific compatibility requirements are documented.
- Supported, Partially Supported, and Unsupported classifications are defined.
- Pending Validation is distinguished from a support classification.
- The compatibility matrix records validation status.
- Syntax and runtime validation requirements are established.
- External tool compatibility is treated independently.
- Version upgrades and deprecation follow a documented process.
- Compatibility claims are backed by validation evidence.

---

<div align="center">HETFS LTD. — Code for a Brighter Future

</div>
