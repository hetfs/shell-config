HETFS Shell Config — External Tool Integration

Project: HETFS Shell Config
Document: External Tool Integration
Status: Proposed
Version: 1.1
Last Updated: 2026-12-21

---

1. Purpose

This document defines the architecture and engineering requirements for integrating external command-line tools with HETFS Shell Config.

It establishes a consistent integration model across the five officially supported shells:

- "Bash" (https://www.gnu.org/software/bash/)
- "Zsh" (https://www.zsh.org/)
- "Fish" (https://fishshell.com/)
- "PowerShell 7+" (https://github.com/PowerShell/PowerShell)
- "Nushell" (https://www.nushell.sh/)

The document covers executable discovery, capability detection, shell initialization, command integration, completion support, optional features, compatibility, performance, and failure handling.

The primary objective is to provide consistent shell-side integrations without making Shell Config responsible for installing, updating, or maintaining external applications.

External integrations MUST respect the environment requirements defined in "Environment Management" (./environment-management.md) and the execution contexts defined in "Startup Lifecycle" (./startup-lifecycle.md).

2. Scope

2.1 In scope

HETFS Shell Config MAY provide:

- External executable discovery.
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
- Startup-context-aware integration loading.

2.2 Out of scope

HETFS Shell Config does not own:

- Installing external tools.
- Updating or removing external tools.
- Managing operating-system packages.
- Managing system-wide dependencies.
- Defining package-manager policies.
- Maintaining native configuration files belonging to external tools.
- Managing terminal emulator configuration.
- Replacing native shell functionality without an explicit architectural decision.
- Deploying user-level application configurations.
- Managing application-specific plugin ecosystems.

These responsibilities remain outside the scope of this project.

3. Architectural Principles

3.1 Optional by default

External tools are optional unless an explicit dependency decision establishes otherwise.

A missing optional executable MUST NOT prevent a shell from starting or disable unrelated functionality.

An integration MUST NOT silently convert an optional tool into a mandatory dependency.

3.2 Native-first integration

Integrations MUST use documented, supported mechanisms provided by the target shell and external tool.

Shell Config MUST NOT introduce unnecessary compatibility layers or replace native shell behavior merely to create uniformity.

3.3 Explicit capability detection

Executable presence does not prove that every integration feature is supported.

An integration MUST verify the capabilities it requires before enabling them.

For example:

- An executable may exist but be incompatible with the expected interface.
- A tool may be installed without its shell integration component.
- A completion definition may require a particular tool version.
- A prompt integration may require interactive shell execution.
- A tool may expose different integration interfaces across operating systems.

3.4 Graceful degradation

When an optional integration is unavailable, Shell Config MUST continue with the remaining supported functionality.

Failures MUST be isolated to the affected integration.

3.5 Clear ownership

Shell Config owns its shell-side integration code. It does not assume ownership of external applications or their native configuration systems.

3.6 Cross-shell consistency

Shell Config SHOULD provide consistent behavior where practical while respecting differences in shell syntax, execution models, environment handling, and completion systems.

Cross-shell consistency MUST NOT require identical implementation mechanisms.

3.7 Minimal startup overhead

Integrations MUST NOT introduce unnecessary startup processes, repeated executable lookups, expensive version checks, network operations, or blocking activities.

3.8 Startup-context awareness

Integrations MUST respect the execution context of the current shell.

The implementation MUST distinguish between login, interactive, and non-interactive execution where those distinctions apply.

Interactive-only integrations MUST NOT load during non-interactive execution.

3.9 Environment consistency

Integrations MUST use the environment established by the shell's environment initialization stage.

They MUST NOT independently reconstruct PATH or override inherited environment values without an explicit requirement.

4. Supported Shells

External-tool integrations MUST explicitly declare which of the five supported shells they support.

Shell| Integration language or mechanism
Bash| Bash functions, aliases, completion, and initialization
Zsh| Zsh functions, aliases, completion, and initialization
Fish| Fish functions, abbreviations, completions, and initialization
PowerShell 7+| PowerShell functions, aliases, argument completers, and initialization
Nushell| Nushell commands, aliases, completions, and environment configuration

An integration implemented for one shell MUST NOT be assumed to work in another.

Shell-specific integration code MUST use the target shell's native syntax and documented interfaces.

PowerShell support MUST target PowerShell 7+. Windows PowerShell 5.1 MUST NOT be introduced as a compatibility requirement.

Platform support MUST follow "Shell and Platform Support" (./shell-support.md). An integration MUST NOT claim support for a platform merely because its external tool is available there.

5. External-Tool Integration Model

Each integration SHOULD follow a consistent logical lifecycle.

flowchart TD
    A["Shell startup"] --> B["Detect execution context"]
    B --> C{"Integration applicable?"}
    C -->|No| Z["Skip integration"]
    C -->|Yes| D["Check enablement"]
    D --> E{"Enabled?"}
    E -->|No| Z
    E -->|Yes| F["Discover executable"]
    F --> G{"Executable available?"}
    G -->|No| Z
    G -->|Yes| H["Check required capabilities"]
    H --> I{"Capabilities supported?"}
    I -->|No| Z
    I -->|Yes| J["Initialize shell integration"]
    J --> K["Register optional features"]
    K --> L["Integration available"]

The lifecycle MUST NOT perform installation, updates, downloads, or native configuration deployment.

5.1 Integration stages

Stage| Responsibility
Execution-context detection| Determine whether the integration is applicable to the current shell execution context.
Enablement check| Determine whether the integration is enabled.
Executable discovery| Locate the required executable using native command-resolution mechanisms.
Capability detection| Verify required functionality and compatibility.
Initialization| Load the supported shell integration.
Feature registration| Register approved functions, aliases, completions, or prompt features.
Failure handling| Skip unavailable functionality without disrupting startup.

An integration MAY omit stages that are not relevant to its documented interface.

5.2 Integration isolation

Each integration MUST be independently loadable and independently disableable through its documented configuration mechanism.

A failure in one integration MUST NOT prevent unrelated integrations from initializing.

The implementation MUST avoid shared mutable state between unrelated integrations unless an explicit dependency requires it.

6. Integration Contract

Every external-tool integration MUST define its requirements before implementation.

6.1 Required metadata

An integration specification MUST identify:

Field| Description
Integration ID| Stable, unique integration identifier
Tool name| External executable or application name
Purpose| Reason for integrating the tool
Supported shells| Shells that receive the integration
Supported platforms| Operating systems and environments where it is supported
Execution contexts| Login, interactive, non-interactive, or other applicable contexts
Executable requirements| Required executable names and discovery expectations
Version requirements| Minimum, maximum, or tested versions where applicable
Required capabilities| Features necessary for the integration
Initialization method| Documented shell integration mechanism
Optional features| Completions, aliases, functions, prompt support, or other features
Configuration ownership| Owner of the tool's native configuration
Environment requirements| Required variables or PATH entries
Failure behavior| Expected behavior when requirements are not met
Validation method| Tests used to verify the integration

6.2 Integration requirements

An integration MUST:

- Use documented interfaces.
- Verify required executables before invoking them.
- Avoid assuming installation locations.
- Respect the active shell and platform.
- Respect the current execution context.
- Use the environment established by Shell Config.
- Avoid changing unrelated shell behavior.
- Avoid overwriting user-owned configuration.
- Avoid network access during startup.
- Avoid installation or update operations.
- Fail without interrupting unrelated initialization.
- Document its dependencies and limitations.
- Declare its compatibility status.

6.3 Environment requirements

An integration that depends on environment variables or executable paths MUST document those requirements.

It MUST use the environment management mechanisms defined in "Environment Management" (./environment-management.md).

An integration MUST NOT:

- Replace the complete PATH.
- Add duplicate PATH entries.
- Override existing user-provided values without an explicit policy.
- Assume that a particular installation directory exists.
- Create missing directories during startup.

7. Executable Discovery

7.1 Discovery mechanism

Shell Config SHOULD use native command-resolution mechanisms.

It MUST NOT assume that every executable is installed in a common directory.

Examples include:

Shell| Discovery mechanism
Bash| "command -v"; use executable-specific lookup when necessary
Zsh| "command -v" or native command lookup
Fish| "type -q" or native executable lookup
PowerShell 7+| "Get-Command"
Nushell| Native command resolution

The implementation MUST distinguish between executable availability and successful integration.

Where command resolution can return aliases, functions, or built-in commands, the integration MUST verify that the resolved command satisfies its executable requirements.

7.2 PATH considerations

Executable discovery depends on the active environment.

Integrations MUST account for:

- Platform-specific executable names.
- PATH ordering.
- User-level installation locations.
- System-level installation locations.
- Windows executable extensions.
- WSL and MSYS2 environment differences.
- Changes to PATH made by earlier initialization stages.

Shell Config MUST NOT modify PATH solely to compensate for an undocumented or incorrect tool installation.

PATH construction, ordering, and environment ownership are defined in "Environment Management" (./environment-management.md).

7.3 Discovery failures

When an executable cannot be found:

- Skip the affected integration.
- Preserve normal shell startup.
- Avoid repeated discovery attempts during the same initialization.
- Do not install or download the missing tool.
- Provide diagnostics only when explicitly requested or when a failure requires actionable reporting.

7.4 Executable resolution safety

An integration MUST NOT execute an arbitrary command merely because a matching executable name appears in an untrusted directory.

Where executable trust matters, the integration SHOULD validate the resolved path against its documented expectations.

Shell Config MUST NOT introduce privileged command execution or assume that user-level PATH entries are appropriate for elevated processes.

8. Version and Capability Detection

8.1 Version checks

Version checks MUST be introduced only when the integration depends on version-specific behavior.

Shell Config SHOULD NOT execute every external tool's version command during every startup without a demonstrated requirement.

Where version detection is necessary:

- Use a documented version interface.
- Handle unexpected output.
- Avoid assuming a particular version format.
- Compare versions using a reliable method.
- Define behavior for unsupported versions.
- Avoid repeating the check unnecessarily within the same initialization.

8.2 Capability checks

Capability checks are preferable when a tool exposes a stable way to detect a specific feature.

An integration SHOULD verify the functionality it actually needs rather than relying only on an arbitrary version threshold.

Capability detection MUST NOT require network access or installation operations.

8.3 Compatibility policy

Every integration MUST declare its compatibility status.

Status| Meaning
Supported| The integration has been implemented and validated for the declared environment.
Partially supported| Some features or environments are unavailable or unvalidated.
Unsupported| The integration is intentionally unavailable for the declared environment.
Pending validation| Compatibility has not yet been established.

A tool's upstream support for a shell does not automatically establish HETFS integration support.

Compatibility MUST be evaluated for the actual combination of:

- Shell and version.
- Operating system and version.
- Execution environment.
- Integration features.
- Required external tool versions.

9. Shell-Specific Integration

External tools MUST use the native integration mechanisms of each supported shell.

9.1 Bash

Potential integration mechanisms include:

- Shell functions.
- Aliases.
- Completion scripts.
- Documented initialization commands.
- Interactive-only initialization.

Requirements:

- Keep interactive integrations out of non-interactive startup.
- Avoid unconditional external command execution.
- Respect existing user-defined functions and aliases.
- Avoid modifying global shell behavior without an explicit decision.
- Preserve compatibility with supported Bash environments.
- Use Bash-native syntax for Bash-specific integration code.

Reference: "GNU Bash Manual" (https://www.gnu.org/software/bash/manual/).

9.2 Zsh

Potential integration mechanisms include:

- Shell functions.
- Aliases.
- Completion system integration.
- Documented initialization commands.
- Zsh-specific hooks.

Requirements:

- Respect native Zsh startup ordering.
- Avoid unnecessary repeated completion initialization.
- Preserve user-defined functions and aliases.
- Avoid Bash-specific integration scripts.
- Use Zsh-native behavior where available.
- Keep interactive-only integrations out of non-interactive execution.

Reference: "Zsh Documentation" (https://zsh.sourceforge.io/Doc/).

9.3 Fish

Potential integration mechanisms include:

- Fish functions.
- Abbreviations.
- Completions.
- Event handlers.
- Documented initialization commands.

Requirements:

- Use native Fish syntax.
- Avoid POSIX shell syntax where Fish-specific behavior is required.
- Respect Fish variable scopes.
- Keep interactive-only behavior out of non-interactive execution.
- Avoid duplicate event handlers and repeated registration.
- Preserve existing user-defined functions and abbreviations.

Reference: "Fish Documentation" (https://fishshell.com/docs/current/).

9.4 PowerShell 7+

Potential integration mechanisms include:

- Functions.
- Aliases.
- Argument completers.
- Documented initialization commands.
- PowerShell-native command discovery.

Requirements:

- Use PowerShell 7+ syntax and APIs.
- Avoid Windows PowerShell 5.1 compatibility assumptions.
- Avoid writing directly to profile files.
- Avoid unexpected pipeline output.
- Preserve native command discovery and execution behavior.
- Respect PowerShell's profile execution contexts.
- Keep interactive-only integrations out of non-interactive execution.

Reference: "PowerShell Documentation" (https://learn.microsoft.com/powershell/).

9.5 Nushell

Potential integration mechanisms include:

- Custom commands.
- Aliases.
- Environment configuration.
- Native completion definitions.
- Documented initialization commands.

Requirements:

- Use Nushell-native syntax and data structures.
- Avoid assuming POSIX shell semantics.
- Respect Nushell environment scoping.
- Avoid importing incompatible shell scripts.
- Preserve native command and pipeline behavior.
- Respect Nushell's startup and execution contexts.

Reference: "Nushell Documentation" (https://www.nushell.sh/book/).

10. Optional Integration Categories

External-tool integrations SHOULD be grouped by functionality.

Category| Description| Examples
Command-line utilities| Improve common command-line workflows| "bat", "eza", "fd", "ripgrep"
Navigation| Improve directory navigation| "zoxide"
Interactive selection| Provide interactive search and selection| "fzf"
Environment management| Load project-specific environment variables| "direnv"
Prompt integration| Provide a configurable shell prompt| "starship"
Terminal file management| Provide interactive file management| "yazi"

These examples describe potential integration categories. They do not establish approved dependencies, required tools, installation requirements, or a commitment to implement every integration.

No external CLI tool becomes an approved dependency merely because it appears in this document.

11. Native Configuration Ownership

External tools frequently provide their own configuration systems.

Examples include:

- Configuration files.
- Theme definitions.
- Key bindings.
- Plugin settings.
- Environment variables.
- Application-specific completion definitions.

Shell Config MUST NOT become the source of truth for these native configurations.

11.1 Ownership rules

- Shell Config owns only its shell-side integration code.
- Tool-native configuration remains outside Shell Config.
- Shell Config MUST NOT independently deploy competing copies of native tool configurations.
- Tool installation and updates remain outside the project.
- Shell Config MUST NOT overwrite user-owned configuration.
- Integration code MUST NOT silently create competing configuration files.
- Shell Config MUST NOT assume that an integration grants it ownership of the external tool.

11.2 Configuration discovery

When an external tool requires a configuration path, Shell Config SHOULD use the tool's documented configuration discovery mechanism.

It MUST NOT invent configuration paths or environment variables.

Any integration that requires a custom configuration path MUST document:

- Why the override is necessary.
- Who owns the configuration.
- Whether the override is optional.
- How existing user settings are preserved.
- How the override affects other tool integrations or processes.

12. Command Wrappers, Aliases, and Functions

Shell Config MAY expose shell-side conveniences when they provide clear value.

12.1 Aliases

Aliases SHOULD remain:

- Optional where practical.
- Clearly documented.
- Consistent with native shell conventions.
- Free from unexpected argument transformations.

Shell Config MUST NOT replace important native commands without an explicit architectural decision.

12.2 Functions

Functions are appropriate when an integration requires:

- Argument handling.
- Conditional execution.
- Shell-specific behavior.
- A stable interface around an optional executable.

Functions MUST preserve meaningful exit codes and command output.

12.3 Command precedence

An integration MUST NOT silently shadow:

- Existing user functions.
- Existing aliases.
- Native shell commands.
- Commands provided by other installed tools.

Any intentional command replacement MUST be explicitly documented and validated.

12.4 Wrapper behavior

Command wrappers MUST preserve expected command semantics.

They SHOULD:

- Forward supported arguments without unexpected modification.
- Preserve standard input and output behavior.
- Return the underlying command's meaningful exit status.
- Avoid introducing unnecessary subprocesses.
- Report missing dependencies without terminating the shell.

A wrapper MUST NOT conceal a failed command by returning a successful status.

13. Completion Integration

Shell Config MAY provide completion integration when the external tool supports a documented completion interface.

13.1 Completion requirements

Completion integrations MUST:

- Use native completion mechanisms.
- Load completion definitions only in appropriate contexts.
- Avoid duplicate registration.
- Avoid unnecessary startup execution.
- Respect existing completion configuration.
- Handle missing completion files or executables gracefully.
- Validate completion behavior independently from executable availability.

13.2 Shell-specific behavior

Completion support MUST be declared per shell.

Support in one shell does not imply support in the others.

A completion implementation MUST use the target shell's native completion interface.

13.3 Failure handling

Missing or incompatible completion support MUST NOT prevent the underlying executable from being used.

Completion failures MUST remain isolated from unrelated shell functionality.

14. Prompt Integration

Prompt integrations require special consideration because prompt initialization can execute during interactive shell startup and command execution.

14.1 Requirements

Prompt integrations MUST:

- Initialize only in supported interactive contexts.
- Use the tool's documented shell integration.
- Avoid duplicate initialization.
- Preserve user-selected prompt configuration.
- Avoid writing directly to native tool configuration files.
- Prevent unexpected startup output.
- Avoid expensive operations on every prompt refresh.
- Fail safely when the prompt executable is unavailable.

14.2 Prompt configuration boundary

Prompt integration MUST NOT make Shell Config responsible for the prompt application's native configuration.

Shell Config MAY initialize the documented shell hook or command required by the prompt application.

The prompt application's themes, settings, and other native configuration remain outside this project's scope.

15. Startup and Loading Performance

15.1 Startup behavior

External integrations MUST respect the startup lifecycle defined in "Startup Lifecycle" (./startup-lifecycle.md).

The implementation SHOULD:

- Avoid repeated executable discovery.
- Avoid unnecessary subprocesses.
- Avoid repeated version checks.
- Avoid loading unrelated integration modules.
- Prefer lightweight capability checks.
- Use lazy loading where it provides measurable value.
- Keep non-interactive initialization minimal.
- Initialize dependent integrations only after required environment values are available.

15.2 Execution-context policy

Integration loading MUST follow these general rules:

Integration type| Expected execution context
Required environment setup| Contexts where the required child-process environment must be available
Command discovery and lightweight checks| Contexts explicitly required by the integration
Interactive aliases and functions| Interactive sessions
Interactive completions| Appropriate interactive completion contexts
Prompt integration| Interactive sessions
Terminal-dependent enhancements| Interactive sessions with the required terminal capabilities

These rules describe architectural expectations. Each shell's native startup behavior determines the exact loading mechanism.

15.3 Initialization isolation

Each integration SHOULD be independently loadable.

A failure in one integration MUST NOT prevent other integrations from initializing.

An integration MUST NOT change the state of unrelated modules.

15.4 Output hygiene

Shell initialization MUST NOT emit unexpected output.

Integrations MUST avoid:

- Startup banners.
- Unrequested informational messages.
- Debug output.
- Progress indicators.
- Unhandled errors.
- Unintended pipeline output in PowerShell.

Diagnostics SHOULD be available through an explicit troubleshooting mechanism.

16. Security Requirements

External-tool integration MUST follow a conservative security model.

Shell Config MUST NOT:

- Download executable code during startup.
- Execute remote scripts.
- Install or update external tools.
- Disable executable validation.
- Execute commands from untrusted configuration paths.
- Expose secrets through diagnostic output.
- Modify system-wide configuration.
- Require administrator privileges for ordinary initialization.
- Introduce untrusted directories into privileged execution paths.

Integration scripts MUST use trusted executable resolution and avoid unsafe command construction.

External tools MUST be treated as independent executable dependencies, not trusted merely because they are optional.

16.1 Initialization output

Integrations MUST handle errors and output deliberately.

An integration that evaluates generated shell code MUST verify that the source is the expected executable and that the interface is documented.

It MUST NOT evaluate arbitrary content from untrusted paths or network sources.

16.2 User configuration

Integration code MUST NOT overwrite user-owned configuration.

Any operation that modifies persistent files is outside the normal startup integration lifecycle and requires a separate, explicitly approved design.

17. Platform Compatibility

Integration support MUST account for platform-specific behavior.

Environment| Integration considerations
Linux| Native executable resolution, permissions, and shell-specific integration files
macOS| System and user installation paths, executable resolution, and shell startup behavior
Windows| Executable extensions, PowerShell command discovery, and native process behavior
WSL| Linux shell behavior combined with Windows interoperability and PATH considerations
MSYS2| POSIX compatibility environment and its own executable resolution behavior
Git Bash| Bash compatibility and Windows executable interoperability

These environments MUST NOT be treated as interchangeable.

Each integration MUST declare the environments in which it has been tested.

WSL, MSYS2, and Git Bash compatibility MUST be evaluated separately from native Windows and Linux compatibility.

The authoritative shell and platform support classifications are maintained in "Shell and Platform Support" (./shell-support.md).

An integration MUST NOT claim a supported environment until its required validation has been completed.

18. Validation and Testing

External-tool integrations require independent validation.

18.1 Static validation

Validate shell-specific source files with the appropriate native parser or syntax checker.

Shell| Validation
Bash| "bash -n"
Zsh| "zsh -n"
Fish| "fish --no-execute"
PowerShell 7+| Native PowerShell parser validation
Nushell| Native Nushell parser validation

The CI environment MUST provide the corresponding shell runtime.

Validation commands MUST be checked against the declared minimum supported shell versions.

18.2 Integration validation

Each integration SHOULD test:

- Executable available and compatible.
- Executable unavailable.
- Executable available but incompatible.
- Integration explicitly disabled.
- Login shell execution where applicable.
- Interactive shell execution.
- Non-interactive shell execution.
- Existing user-defined command conflicts.
- Missing optional completion support.
- Repeated initialization.
- Failure isolation.
- Missing required environment values.
- Unexpected initialization output.

18.3 Regression testing

Tests MUST confirm that:

- Native shell commands remain available.
- Unrelated integrations continue working.
- Startup does not perform installation or network operations.
- Existing user configuration remains unchanged.
- Missing optional tools do not break shell startup.
- Initialization remains idempotent.
- Non-interactive execution remains safe.
- Integration failures do not corrupt unrelated shell state.

18.4 Test isolation

Integration tests MUST NOT modify the developer's real shell configuration or user-owned tool settings.

Use temporary test environments and controlled executable fixtures where practical.

Tests SHOULD cover both available and unavailable executable scenarios without depending on the developer's installed applications.

18.5 Compatibility evidence

Integration compatibility MUST be supported by validation evidence.

Evidence SHOULD identify:

- Shell and version.
- Operating system and version.
- Execution environment.
- Integration and feature tested.
- External tool and version.
- Tests performed.
- Known limitations.
- Validation date.

Passing syntax validation alone MUST NOT be considered proof of functional integration compatibility.

19. Diagnostics

Shell Config SHOULD provide a consistent way to inspect integration status.

Diagnostics SHOULD be able to report:

- Integration identifier.
- Supported shell.
- Detected platform.
- Execution context.
- Executable availability.
- Detected executable path, where appropriate.
- Version information when required.
- Required capability status.
- Initialization status.
- Compatibility status.
- Failure reason.

Diagnostics MUST NOT expose secrets or unnecessary environment data.

Normal shell startup MUST remain quiet unless the user explicitly enables diagnostic output.

19.1 Diagnostic behavior

Diagnostics SHOULD distinguish between:

- Integration disabled.
- Executable unavailable.
- Unsupported executable version.
- Required capability unavailable.
- Unsupported shell.
- Unsupported platform.
- Initialization failure.
- Successful initialization.

A skipped optional integration MUST NOT automatically be reported as a shell startup failure.

20. Architectural Constraints

The following constraints are mandatory:

1. External tools remain optional by default.
2. Shell Config MUST NOT install or update tools.
3. Native tool configuration remains outside Shell Config ownership.
4. Integrations MUST support only explicitly declared shells and platforms.
5. Executable discovery MUST use native shell mechanisms.
6. Missing optional tools MUST NOT break startup.
7. Integrations MUST NOT introduce unexpected startup output.
8. No tool is an approved dependency solely because it is listed as an example.
9. Integrations MUST use documented shell interfaces.
10. All integrations MUST be independently validated.
11. Each integration MUST preserve unrelated shell functionality.
12. Integrations MUST respect the environment management requirements.
13. Integrations MUST respect the startup lifecycle and execution context.
14. Interactive-only features MUST NOT load in non-interactive execution.
15. PowerShell support MUST target PowerShell 7+.
16. Shell Config MUST remain focused on Bash, Zsh, Fish, PowerShell 7+, and Nushell.
17. Integration failures MUST be isolated.
18. Compatibility claims MUST be supported by validation evidence.

21. Open Architectural Decisions

The following decisions remain open and MUST be resolved before the corresponding implementation begins.

Decision| Current position
External-tool dependency baseline| Not established
Required external tools| None established
Approved optional integrations| Pending evaluation
Minimum supported tool versions| Defined per integration when justified
Integration enablement mechanism| Pending implementation design
Integration diagnostics interface| Pending implementation design
Completion strategy| Native shell mechanisms preferred
Prompt integration strategy| Optional and user-configuration-aware
Lazy-loading strategy| Evaluate per integration
Integration module layout| Pending repository structure design
Executable trust policy| Pending security requirements
Integration validation matrix| Pending implementation planning

These decisions MUST NOT be silently resolved through implementation assumptions.

22. Acceptance Criteria

This architecture document is ready for implementation when:

- [ ] All five supported shells have defined integration boundaries.
- [ ] External-tool installation and updates remain outside Shell Config.
- [ ] Native tool configuration ownership is explicit.
- [ ] Executable discovery uses native shell mechanisms.
- [ ] Capability detection is required where integration behavior depends on it.
- [ ] Missing optional tools are handled gracefully.
- [ ] Integration failures are isolated.
- [ ] Shell startup remains lightweight and quiet.
- [ ] Integrations respect login, interactive, and non-interactive execution contexts.
- [ ] Completion and prompt integrations follow shell-native mechanisms.
- [ ] User-owned configuration is preserved.
- [ ] Environment requirements align with Environment Management.
- [ ] Startup requirements align with Startup Lifecycle.
- [ ] Platform-specific behavior is documented.
- [ ] Compatibility claims require validation evidence.
- [ ] Testing and diagnostics requirements are defined.
- [ ] No external tool is treated as an approved dependency without an explicit decision.

23. References

- "GNU Bash Manual" (https://www.gnu.org/software/bash/manual/)
- "Zsh Documentation" (https://zsh.sourceforge.io/Doc/)
- "Fish Documentation" (https://fishshell.com/docs/current/)
- "PowerShell Documentation" (https://learn.microsoft.com/powershell/)
- "Nushell Documentation" (https://www.nushell.sh/book/)

24. Related Architecture Documents

- "Architecture Overview" (./overview.md)
- "Architecture" (./architecture.md)
- "Shell and Platform Support" (./shell-support.md)
- "Configuration Contract" (./configuration-contract.md)
- "Environment Management" (./environment-management.md)
- "Repository Boundaries" (./repository-boundaries.md)
- "Module Design" (./module-design.md)
- "Startup Lifecycle" (./startup-lifecycle.md)

---

<div align="center">Same workflow. Same muscle memory. Any OS.

HETFS LTD. — Code for a Brighter Future

</div>
