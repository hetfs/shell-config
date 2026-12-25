# Bash and Zsh Feature Parity

This document tracks behavioral parity between the Bash and Zsh implementations of HETFS Shell Config.

Parity means predictable behavior, not identical code. Shell-native implementations are expected where appropriate, provided they satisfy the same applicable configuration contract.

This document distinguishes implementation from verification. The presence of source code does not establish that behavior has been tested or verified.

## 1. Scope

This document covers:

- Bash implementation.
- Zsh implementation.
- Shared configuration behavior.
- Intentional differences between shells.
- Verification requirements and outstanding work.

It does not establish feature parity for Fish, PowerShell, or Nushell.

## 2. Status Definitions

Every implementation is assigned one of four statuses.

| Status | Definition |
| --- | --- |
| Implemented | Functionality exists in the source. |
| Not Implemented | Required functionality is absent. |
| Needs Verification | Implementation exists, but acceptance criteria have not been sufficiently verified, or implementation coverage is incomplete. |
| Intentional | An accepted shell-specific difference, supported by documented architectural rationale. |

Status rules:

- **Implemented** describes source availability, not test coverage.
- **Needs Verification** requires an identifiable test scenario or an explicitly identified coverage gap.
- **Not Implemented** identifies a missing requirement, not an untested implementation.
- **Intentional** requires documented justification.
- A feature must not be considered verified solely because startup tests pass.
- When implementation exists only in some modules, assess the feature's overall coverage rather than treating partial implementation as complete.

## 3. Feature Parity Matrix

### 3.1 Startup and initialization

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| Interactive boundary | Implemented | Implemented | Non-interactive sessions skip interactive initialization. |
| Disable control | Implemented | Implemented | Each documented disable variable prevents the corresponding initialization. |
| Repeat initialization | Needs Verification | Implemented | Repeated sourcing must not produce unintended duplicate initialization or side effects. |
| Required module loading | Implemented | Implemented | Missing, unreadable, and failing required modules are reported. |
| Optional module loading | Implemented | Implemented | Missing optional modules are skipped; failures do not block subsequent modules. |
| Initialization order | Implemented | Implemented | Modules load in documented dependency order. |
| Fallback prompt | Implemented | Implemented | Native prompt is available when Starship is unavailable or disabled. |
| Startup side effects | Needs Verification | Needs Verification | Startup performs no installation, downloads, network access, or directory creation. |

### 3.2 Configuration ownership and precedence

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| Existing alias preservation | Implemented | Needs Verification | Existing user aliases survive under user precedence across applicable modules. |
| Existing function preservation | Implemented | Needs Verification | Existing user functions survive under user precedence across applicable modules. |
| HETFS conflict replacement | Implemented | Needs Verification | HETFS definitions replace conflicting definitions under hetfs precedence. |
| Invalid precedence handling | Implemented | Needs Verification | Invalid values produce a warning and fall back to user. |
| Local configuration loading | Implemented | Implemented | Existing local configuration is loaded without being overwritten or regenerated. |
| Local configuration precedence | Needs Verification | Needs Verification | Local definitions cannot bypass the selected ownership policy. |
| Local configuration deployment protection | Needs Verification | Needs Verification | Deployment does not overwrite or modify user-owned local configuration. |

**Partial Zsh implementation**

`HETFS_CONFIG_PRECEDENCE` is implemented in the general, Git, eza, Docker, SSH, and Zoxide modules. These modules contain source-level handling for alias or function conflicts and invalid values.

The plugin module defines `zplugin-update` and preserves an existing user definition, but does not currently apply `HETFS_CONFIG_PRECEDENCE`. Other command definitions must be audited for equivalent ownership handling.

Dedicated Zsh precedence tests are missing. Existing alias preservation, function preservation, HETFS conflict replacement, and invalid-value fallback therefore remain unverified.

**Ownership policy**

The selected ownership policy determines which conflicting definition takes precedence:

- `user`: preserve existing user definitions.
- `hetfs`: HETFS-managed definitions take precedence over conflicting user definitions.
- Invalid values: report a warning and fall back to `user`.

Loading a local configuration file must not bypass this policy. A local file may provide user configuration, but it must not become an unconditional final override when `hetfs` precedence is active.

Local configuration loading, definition precedence, and deployment protection are separate requirements and must be tested independently.

The shared contract is defined in the Configuration Contract.

### 3.3 Environment and platform

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| XDG environment | Implemented | Implemented | Defaults respect existing valid user values. |
| User PATH preservation | Implemented | Implemented | Existing PATH entries remain intact and are not duplicated. |
| Relative XDG path rejection | Needs Verification | Implemented | Relative XDG values are replaced with appropriate absolute defaults. |
| Platform detection | Implemented | Intentional | Bash provides platform-specific detection; Zsh does not require an equivalent module. |
| Homebrew detection | Implemented | Intentional | Platform-specific behavior remains in its appropriate implementation. |

### 3.4 Shell behavior

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| Editor selection | Implemented | Implemented | Override, existing preferences, and fallback selection follow documented precedence. |
| Automatic directory changes | Implemented | Implemented | Directory navigation works with the native shell option. |
| Shell-specific options | Intentional | Intentional | Each shell enables its documented options without requiring identical option names. |
| History configuration | Implemented | Implemented | Defaults, existing values, and configured opt-outs behave as documented. |
| Completion | Implemented | Implemented | Native completion initializes without duplicate initialization or unexpected prompts. |
| Prompt integration | Implemented | Implemented | Starship and fallback prompt selection behave correctly. |

### 3.5 Aliases and utilities

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| General aliases | Implemented | Implemented | Shared alias behavior follows the ownership contract. |
| Eza aliases | Implemented | Implemented | Installed Eza and fallback listing behavior are correct. |
| Git aliases | Implemented | Implemented | Expected shortcuts are available without modifying Git configuration. |
| Docker aliases | Implemented | Implemented | Docker and Compose shortcuts behave as documented. |
| SSH aliases | Implemented | Implemented | SSH helpers respect optional dependencies. |
| General utility functions | Not Implemented | Not Implemented | Inventory required general functions and implement or explicitly exclude each one. |

**General functions audit**

The Bash `functions.bash` module currently contains documentation comments but no function implementations.

The Zsh implementation has no confirmed equivalent general-purpose functions module.

This is an implementation gap, not simply a verification gap.

Before implementation:

1. Inventory the intended general-purpose functions.
2. Classify each function as shared, shell-specific, or intentionally excluded.
3. Define expected behavior and dependencies.
4. Implement required functionality in both shells where applicable.
5. Add corresponding tests.
6. Document intentional differences.

Application-specific helpers must remain in their respective modules.

### 3.6 Optional integrations

| Feature | Bash | Zsh | Verification requirement |
| --- | --- | --- | --- |
| fzf | Implemented | Implemented | Missing dependencies and initialization failures are handled correctly. |
| Zoxide | Implemented | Implemented | Existing user commands are preserved according to the ownership contract. |
| Starship | Implemented | Implemented | Existing prompt behavior is preserved when integration is disabled or unavailable. |
| Zsh plugins | Intentional | Implemented | Plugins remain optional and failures do not block unrelated configuration. |

Bash and Zsh do not need identical integration mechanisms. They must provide equivalent documented behavior where the integration applies.

## 4. Configuration Contract Compliance

Feature parity alone is insufficient. Both implementations must satisfy the shared configuration requirements.

The Configuration Contract remains the authoritative specification for these requirements.

| Contract requirement | Bash | Zsh | Acceptance criterion |
| --- | --- | --- | --- |
| Required failure reporting | Needs Verification | Needs Verification | Missing and failing required modules produce diagnostics and stop initialization. |
| Optional failure handling | Needs Verification | Needs Verification | Optional failures are reported without blocking subsequent modules. |
| Missing optional dependencies | Needs Verification | Needs Verification | Missing optional tools are skipped without unexpected output. |
| Non-interactive startup | Implemented | Implemented | Interactive modules do not load in non-interactive sessions. |
| No network access during startup | Needs Verification | Needs Verification | Startup succeeds without network access and makes no network requests. |
| No installation during startup | Needs Verification | Needs Verification | Startup never installs or updates software. |
| No directory creation during startup | Needs Verification | Needs Verification | Startup does not create configuration or cache directories. |
| No persistent settings changes | Needs Verification | Needs Verification | Startup does not modify persistent application or system settings. |
| Secret-safe diagnostics | Needs Verification | Needs Verification | Diagnostics never expose credentials or sensitive environment values. |
| Unrelated command exit status | Needs Verification | Needs Verification | Diagnostic operations do not alter unrelated command exit statuses. |

### 4.1 Deployment safety

Deployment safety is an operational contract, not a shell feature. It is tracked separately from feature parity.

| Requirement | Bash deployment | Zsh deployment | Acceptance criterion |
| --- | --- | --- | --- |
| Declared asset ownership | Needs Verification | Needs Verification | Deployment writes only declared HETFS-owned assets. |
| Conflict detection | Needs Verification | Needs Verification | Existing unmanaged or modified files are not silently overwritten. |
| Local configuration protection | Needs Verification | Needs Verification | User-owned local configuration remains untouched. |
| Idempotency | Needs Verification | Needs Verification | Repeated deployment does not introduce unnecessary changes. |
| Failure recovery | Needs Verification | Needs Verification | Failed deployment has a documented recovery procedure. |

Deployment implementation and recovery procedures belong in the relevant deployment documentation and tests.

See the Configuration Contract.

## 5. Verification Matrix

Every **Needs Verification** item must have a corresponding test scenario.

The following matrix defines the minimum acceptance scenarios.

| ID | Area | Test scenario | Expected result |
| --- | --- | --- | --- |
| V-01 | Startup | Source configuration in a non-interactive shell. | No interactive initialization or unexpected output. |
| V-02 | Startup | Set the shell-specific disable variable. | Corresponding initialization is skipped. |
| V-03 | Startup | Source configuration repeatedly. | No unintended duplicate initialization or side effects. |
| V-04 | Required modules | Remove or make a required module unreadable. | Initialization reports the failure and stops. |
| V-05 | Required modules | Force a required module to fail. | Failure is reported and initialization stops. |
| V-06 | Optional modules | Remove an optional module. | Initialization continues without an error. |
| V-07 | Optional modules | Force an optional module to fail. | Failure is reported and subsequent modules load. |
| V-08 | Ownership | Define an alias before loading configuration. | Existing alias is preserved under user precedence. |
| V-09 | Ownership | Define a function before loading configuration. | Existing function is preserved under user precedence. |
| V-10 | Ownership | Set precedence to hetfs. | Conflicting HETFS definitions replace existing definitions across applicable modules. |
| V-11 | Ownership | Set an invalid precedence value. | Warning is emitted and user behavior is applied. |
| V-12 | Local configuration | Define conflicting aliases or functions in the local configuration file. | Definitions respect the selected precedence policy; local configuration cannot bypass hetfs precedence. |
| V-13 | Local configuration | Test missing, unreadable, invalid, and failing local configuration files. | Missing files are skipped; existing unreadable or invalid files and source failures are reported. |
| V-14 | Editor | Test override, existing EDITOR/VISUAL, and fallback selection. | Documented editor precedence is respected. |
| V-15 | History | Provide existing history values and disable controls. | Explicit values and opt-outs are respected. |
| V-16 | Completion | Initialize completion repeatedly. | Completion initializes successfully without duplicate setup. |
| V-17 | Integrations | Remove optional integration dependencies. | Unrelated configuration continues to load. |
| V-18 | Prompt | Test Starship available, unavailable, and disabled. | Appropriate prompt is selected. |
| V-19 | Startup safety | Run startup with filesystem monitoring and network access restricted. | No prohibited writes or network requests occur. |
| V-20 | Diagnostics | Trigger failures while checking command status. | Diagnostics do not corrupt unrelated exit statuses. |
| V-21 | Ownership coverage | Audit every module that defines aliases or functions. | Each applicable definition follows the ownership contract. |
| V-22 | Deployment | Run deployment against existing user-owned and modified files. | User-owned files are protected and conflicts are handled according to the deployment contract. |

**Verification evidence**

A feature can move from **Needs Verification** to verified implementation only when:

- Its acceptance criterion passes.
- A corresponding automated test exists where practical.
- The test is included in the relevant CI workflow.
- Any platform-specific limitations are documented.

Passing one startup test does not establish complete shell parity.

## 6. Remaining Work

### P0 — Configuration ownership and precedence

**Task P0-01: Complete and verify definition precedence across Bash and Zsh**

Current state:

- Bash has source-level alias and function ownership handling.
- Zsh implements precedence in the general, Git, eza, Docker, SSH, and Zoxide modules.
- Zsh's `plugins.zsh` defines `zplugin-update` without applying `HETFS_CONFIG_PRECEDENCE`.
- Dedicated Zsh precedence tests are missing.
- Local configuration currently loads after HETFS modules and can override HETFS definitions in both shells, including when `hetfs` precedence is selected. This conflicts with the established ownership policy.

Requirements:

- Audit every module that defines aliases or functions.
- Identify definitions that must participate in the ownership contract.
- Add precedence handling to applicable modules, including the Zsh plugin command.
- Verify that existing aliases are preserved under `user`.
- Verify that existing functions are preserved under `user`.
- Verify that conflicting HETFS definitions replace existing definitions under `hetfs`.
- Verify that invalid precedence values produce a warning and fall back to `user`.
- Correct local configuration loading and ownership behavior so local definitions cannot bypass `hetfs` precedence.
- Update both shell startup test suites to verify the corrected behavior.
- Update the Configuration Contract and shell READMEs to describe the same ownership policy.

Acceptance: Both implementations demonstrate equivalent ownership semantics across applicable modules. Local configuration cannot override HETFS-managed definitions when `hetfs` precedence is active.

**Task P0-02: Audit and implement general utility functions**

Requirements:

- Inventory the intended utility functions.
- Document each function's purpose and dependencies.
- Identify functions that should exist in both shells.
- Implement required functions.
- Document intentional exclusions.
- Add automated tests.

Acceptance: No undocumented general-function parity gaps remain.

### P1 — Startup and contract verification

**Task P1-01: Verify failure handling**

Test required and optional module failures independently in both shells.

Acceptance: Required failures stop initialization; optional failures do not block unrelated modules.

**Task P1-02: Verify non-interactive behavior**

Test Bash and Zsh in interactive and non-interactive contexts.

Acceptance: Interactive functionality is never initialized in non-interactive sessions.

**Task P1-03: Verify startup side effects**

Inspect filesystem and network behavior during initialization.

Acceptance: No installation, downloads, network access, directory creation, or persistent settings modifications occur.

**Task P1-04: Verify definition ownership**

Test aliases, functions, precedence values, invalid configuration, local configuration loading, and local overrides.

Acceptance: Both implementations satisfy the Configuration Contract.

### P1 — Environment and integration verification

**Task P1-05: Verify editor and history behavior**

Test documented defaults, user overrides, and opt-outs.

Acceptance: Both implementations preserve explicit user preferences.

**Task P1-06: Verify completion and prompt behavior**

Test native completion, optional integrations, fallback prompts, and missing dependencies.

Acceptance: Failures are handled according to the Configuration Contract.

### P1 — Deployment verification

**Task P1-07: Verify deployment safety**

Audit Bash and Zsh deployment scripts independently.

Acceptance:

- Only declared HETFS-owned assets are modified.
- Conflicting user files are protected.
- Local configuration is never overwritten or regenerated.
- Repeated deployment is safe.
- Recovery procedures are documented and tested.

### P2 — Platform validation

**Task P2-01: Establish the target-environment validation matrix**

Validate the documented platform combinations independently.

Acceptance: Every claimed supported environment has recorded test evidence, including shell version, operating system, test command, and result.

## 7. Platform Validation Requirements

Platform support must be established independently of feature parity.

The following matrix reflects the target environments defined in the Shell and Platform Support document.

| Environment | Bash | Zsh | Verification |
| --- | --- | --- | --- |
| Linux | Required | Required | Pending |
| WSL | Required | Required | Pending |
| macOS | Required | Required | Pending |
| MSYS2 | Required | Required | Pending |
| Git Bash | Required | Not targeted | Pending for Bash |

A platform must not be marked supported merely because the configuration parses successfully.

Platform validation must exercise the actual shell startup behavior and applicable integrations in the target environment.

## 8. How to Maintain This Document

This document is a working engineering tracker.

When adding or modifying a feature:

1. Update its implementation status.
2. Define the acceptance criterion.
3. Add or update its automated tests.
4. Update the verification matrix.
5. Document intentional shell differences.
6. Update related architecture and shell documentation.

Do not use **Needs Verification** as a permanent holding category. Every outstanding item must have an actionable verification task.

Do not mark a difference **Intentional** without documenting its rationale.

Do not claim platform support without platform-specific evidence.

Keep the Configuration Contract, implementation, tests, and shell READMEs aligned whenever ownership behavior changes.

## 9. Related Documentation

- Configuration Contract
- Startup Lifecycle
- Shell and Platform Support
- Bash Documentation
- Zsh Documentation

---

**Engineering principle:** Shared behavior must be consistent, shell-specific behavior must be intentional, and every claim of parity must be supported by verifiable evidence.
