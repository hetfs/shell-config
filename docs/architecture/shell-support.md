# Shell and Platform Support

**Five shells. Multiple platforms. One support policy.**

| Field | Value |
| --- | --- |
| Project | HETFS Shell Config |
| Status | Proposed |
| Version | 1.1 |
| Last updated | 2026-12-21 |

## 1. Purpose

This document defines the shells and platforms HETFS Shell Config targets, their version requirements, compatibility classifications, validation requirements, and support lifecycle.

It describes intended targets. No target may be called validated or supported without the required evidence.

## 2. Support Principles

- **Native:** Use each shell's own capabilities.
- **Explicit:** Document supported versions and operating systems.
- **Capability-based:** Check features and executables before use.
- **Graceful:** Optional functionality must not break startup.
- **Evidence-based:** Back every compatibility claim with validation.
- **Independent:** Evaluate each shell and platform combination separately.
- **Clear boundaries:** Distinguish native installations from compatibility environments.

## 3. Official Shells

| Shell | Scope | Minimum version |
| --- | --- | --- |
| [Bash](https://www.gnu.org/software/bash/) | Native Bash | 4.4 (pending CI validation) |
| [Fish](https://fishshell.com/) | Native Fish | To be established |
| [Nushell](https://www.nushell.sh/) | Native Nushell | To be established |
| [PowerShell](https://github.com/PowerShell/PowerShell) | Native PowerShell | 7.0 |
| [Zsh](https://www.zsh.org/) | Native Zsh | To be established |

PowerShell 5.1 is out of scope.

Each shell needs a declared minimum version before its implementation is considered stable. That version must reflect:

- Native features, syntax, and runtime behavior used
- Security maintenance and upstream support
- Available validation environments
- Required integrations

A requirement must not be based solely on the latest release.

## 4. Operating Systems

### 4.1 Intended Targets

| Shell | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Bash | Target | Target | Environment-dependent |
| Fish | Target | Target | Environment-dependent |
| Nushell | Target | Target | Target |
| PowerShell 7+ | Target | Target | Target |
| Zsh | Target | Target | Environment-dependent |

"Environment-dependent" means the shell requires a compatible environment on Windows.

### 4.2 Windows

Native Windows, WSL, MSYS2, Git Bash, and other environments are not interchangeable. Configuration must identify the actual environment before applying platform-specific behavior. For example, Bash inside WSL is not native Windows Bash. Each environment needs its own validation evidence.

### 4.3 Linux

Rely on shell-native features, standard environment interfaces, and runtime discovery. Isolate and document distribution-specific behavior. Success on one distribution does not establish support for all.

### 4.4 macOS

Do not assume that:

- The system shell is the interactive shell
- Optional utilities are installed
- Executable locations or user directories are identical across systems
- The system shell meets the minimum version

## 5. Shell Requirements

| Shell | Key considerations | Requirements | Reference |
| --- | --- | --- | --- |
| Bash | Login and interactive modes, startup precedence, completion, history | Keep interactive setup out of non-interactive shells; check completion dependencies; do not assume Bash is the default | [Manual](https://www.gnu.org/software/bash/manual/) |
| Fish | Autoloading, universal variables, events, completion, paths | Use native syntax; do not source Bash or Zsh files; avoid unnecessary wrappers | [Docs](https://fishshell.com/docs/current/) |
| Nushell | Config files, structured pipelines, environment behavior, external commands | Preserve structured data; do not assume POSIX semantics; document version-specific features | [Book](https://www.nushell.sh/book/) |
| PowerShell | Profile scopes, modules, paths, execution policy, OS differences | Use native mechanisms; do not assume Windows-only commands | [Docs](https://learn.microsoft.com/powershell/) |
| Zsh | Startup precedence, completion, widgets, key bindings, prompt | Keep behavior independent of Bash; check completion prerequisites | [Docs](https://zsh.sourceforge.io/Doc/) |

All shells must preserve native startup behavior and be validated against their declared minimum version.

Dedicated PowerShell profile management belongs to `pwsh-config`. This project must not introduce a competing profile lifecycle or deployment mechanism.

## 6. Compatibility Classification

| Status | Criteria |
| --- | --- |
| **Supported** | Shell is available, minimum version is met, configuration and startup and integration tests pass, limitations are documented, and the environment is part of the validation strategy |
| **Partially supported** | Core configuration works, but optional features, validation, or setup have documented limitations |
| **Unsupported** | Shell or capability is unavailable, critical validation fails, or the environment is out of scope |

**Pending validation** is a tracking status for intended targets. It is not a level of support.

## 7. Compatibility Matrix

| Shell | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Bash | Pending | Pending | Pending (environment-dependent) |
| Fish | Pending | Pending | Pending (environment-dependent) |
| Nushell | Pending | Pending | Pending |
| PowerShell 7+ | Pending | Pending | Pending |
| Zsh | Pending | Pending | Pending (environment-dependent) |

Update a status only after validation. Results should record the OS and shell versions, execution environment, test suite, outcome, limitations, and date of last success.

## 8. External Tools

External tools are optional and do not determine whether a shell is supported.

Each integration must document supported shells and platforms, minimum version if any, discovery and initialization, required capabilities, configuration ownership, failure behavior, and test coverage.

When a tool is missing, skip the integration without installing anything or producing unnecessary errors. Base version requirements on documented and tested behavior, not on the latest release.

## 9. Validation

### 9.1 Syntax

| Shell | Mechanism |
| --- | --- |
| Bash | `bash -n` |
| Fish | `fish --no-execute` |
| Nushell | Nushell parser and runtime checks |
| PowerShell | PowerShell parser |
| Zsh | `zsh -n` |

Confirm each command against the minimum version. Syntax checks do not replace runtime testing.

### 9.2 Runtime and Regression

Tests must verify configuration loading, startup, module isolation, error handling, and both interactive and non-interactive behavior. Changes must not:

- Break native shell behavior or automation
- Overwrite or unexpectedly change environment values
- Duplicate `PATH` entries
- Add unnecessary startup dependencies

### 9.3 Platforms and Integrations

Test each platform and compatibility environment separately. For integrations, cover available, missing, unsupported-version, and failed-initialization cases.

## 10. Continuous Integration

CI should check each supported combination independently, including syntax, configuration tests, versions, and startup regressions. It should report unavailable environments explicitly and grow with documented commitments.

A passing workflow implies nothing about untested environments. Every commitment must trace to evidence: shell and OS versions, environment, results, limitations, and workflow reference. Revise claims when evidence becomes outdated.

## 11. Version Policy

Raising a minimum version requires:

1. Identifying the feature or maintenance reason
2. Evaluating affected configurations
3. Updating documentation and validation environments
4. Documenting migration requirements
5. Communicating breaking changes

Review versions approaching or past upstream end of support. Communicate deprecation before changing commitments.

## 12. Failure Handling

| Condition | Behavior |
| --- | --- |
| Unsupported shell version | Report and skip unsupported initialization |
| Missing optional executable | Skip the integration |
| Missing required capability | Disable the component and report it |
| Optional integration failure | Continue startup |
| Invalid core configuration | Report the error |
| Unsupported platform feature | Skip the platform-specific behavior |
| Missing optional file | Continue |

## 13. Support Lifecycle

Review support status when:

- A major shell version is released
- A version reaches end of maintenance
- A platform changes its shell distribution or behavior
- A required capability is deprecated
- CI coverage is lost or unreliable
- A critical regression appears

To deprecate a target:

1. Document the reason.
2. Identify affected shells, platforms, and versions.
3. Assess migration impact.
4. Update the compatibility matrix.
5. Communicate the change.
6. Remove obsolete validation once the decision is final.

## 14. Open Decisions

The following must be recorded before a stable compatibility commitment is published:

- Confirmation of the Bash 4.4 minimum through CI
- Minimum Fish, Nushell, and Zsh versions
- Windows environments for Bash and Zsh
- Windows validation requirements for Fish
- Minimum versions for optional integrations
- Final CI matrix of operating systems and shell versions
- Stable support guarantees for each combination

## 15. Acceptance Criteria

This document is accepted when:

- [ ] All five official shells are documented.
- [ ] PowerShell 7+ is the stated PowerShell compatibility boundary.
- [ ] Linux, macOS, and Windows expectations are defined.
- [ ] Native and subsystem-based environments are distinguished.
- [ ] Shell-specific requirements are documented.
- [ ] Supported, Partially Supported, and Unsupported are defined.
- [ ] Pending Validation is distinguished from a support classification.
- [ ] The compatibility matrix records validation status.
- [ ] Syntax and runtime validation requirements are established.
- [ ] External tool compatibility is treated independently.
- [ ] Version upgrades and deprecation follow a documented process.
- [ ] Compatibility claims are backed by validation evidence.

---

**HETFS LTD. — Code for a Brighter Future**
