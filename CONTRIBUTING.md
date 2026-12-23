# Contributing to HETFS Shell Config

Thank you for your interest in contributing. This project provides modular, cross-platform shell configurations that preserve each shell's native behavior and conventions. Contributions should improve reliability, maintainability, portability, or consistency without unnecessary complexity.

## 1. Project Scope

| Shell | Status | Requirement |
|---|---|---|
| Bash | Current priority | 4.4 or later |
| Zsh | Current priority | Native syntax and startup conventions |
| Fish | Planned | Native syntax and startup conventions |
| PowerShell | Planned | 7.0 or later |
| Nushell | Planned | Native syntax and configuration conventions |

A planned shell is not supported until its implementation and validation are complete. Do not use features newer than a shell's declared minimum version. Note that the macOS system Bash (3.2) does not meet the Bash requirement.

Operating system provisioning, package management, and the configuration of editors, terminal emulators, and other applications belong elsewhere. See [Repository Boundaries](./docs/architecture/repository-boundaries.md).

## 2. Before You Start

1. Read the README and the relevant architecture documentation.
2. Follow the conventions in the existing implementation.
3. Identify the affected shells, platforms, modules, and execution contexts.
4. Check for new dependencies or changes to configuration ownership.
5. Decide how you will validate the change.

Discuss substantial changes before implementing them. Changes to architecture, configuration ownership, supported shells, or established startup behavior require an explicit design decision.

## 3. Development Principles

### Native implementation

Use each shell's native language, startup conventions, and capabilities. Do not introduce a shared configuration language or force shells into identical implementations.

### Safe startup

Normal shell initialization must not:

- Install or update software.
- Download remote content or clone repositories.
- Create persistent files or directories, other than shell-managed state such as history and completion caches.
- Modify unrelated application configuration.
- Require administrative privileges or network connectivity.

Keep provisioning and installation separate from shell startup.

### Optional integrations

Detect external tools before using them. A missing optional dependency must not stop unrelated configuration from loading. Do not assume a particular package manager or installation path.

### User configuration

Preserve user-defined settings and commands. Never silently overwrite user-owned files or introduce unnecessary global state.

### Portability

Detect platforms and capabilities natively. Do not assume that Linux, macOS, Windows, WSL, MSYS2, and Git Bash behave identically.

## 4. Code Standards

Contributed code should:

- Use consistent naming and formatting.
- Quote variables and paths correctly.
- Preserve meaningful exit statuses.
- Avoid unnecessary subprocesses.
- Never evaluate untrusted input.
- Be safe to source repeatedly.
- Comment non-obvious behavior and document side effects.

### Modules

Each module has one clear responsibility. Before adding one, check that the functionality does not belong in an existing module, then define its:

- Responsibility and configuration ownership.
- Prerequisites and loading conditions.
- Supported platforms.
- Failure behavior.
- Validation requirements.

## 5. Documentation

Documentation is part of the implementation. Update it when a change affects behavior, environment variables, startup order, module responsibilities, dependencies, compatibility, installation, user-facing commands, ownership, or security.

Do not describe planned functionality as implemented. Back compatibility claims with validation evidence.

## 6. Testing and Validation

Validate every affected component. Run these commands from the repository root.

### Bash

```bash
# Syntax
bash -n bash/.bashrc
bash -n scripts/macos/setup-bash.sh
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r -n 1 bash -n

# Static analysis (when ShellCheck is available)
shellcheck --shell=bash bash/.bashrc scripts/macos/setup-bash.sh
find bash/modules -type f -name '*.bash' -print0 |
  xargs -0 -r shellcheck --shell=bash
```

The Bash startup regression suite is still being established. A passing syntax check does not replace runtime testing.

### Zsh

```bash
# Syntax
zsh -n zsh/.zshenv
zsh -n zsh/.zshrc
find zsh -type f -name '*.zsh' -print0 |
  xargs -0 -r -n 1 zsh -n

# Startup regression suite
bash tests/zsh/test-startup.sh
```

The suite requires Zsh. Exit status `77` means Zsh was unavailable and the test was skipped, not passed.

### Other shells

Use each shell's native parser and validation tools once its implementation is introduced. Static inspection alone does not establish compatibility.

### Coverage

Where applicable, test startup, interactive and non-interactive isolation, environment preservation, module loading and failures, missing optional tools, repeated initialization, platform-specific behavior, and regressions. Tests must not depend on machine-specific paths or unnecessary applications.

## 7. Pull Requests

Keep each pull request focused. Do not mix unrelated refactoring, formatting, and features. Explain:

1. **Purpose:** the problem being solved.
2. **Scope:** affected shells, modules, files, and platforms.
3. **Implementation:** what changed and why.
4. **Compatibility:** behavior or version implications.
5. **Validation:** checks run, with output where useful, and any you could not run and why.
6. **Documentation:** documents updated.

## 8. Breaking Changes

Changes to documented behavior, configuration variables, startup order, module interfaces, or ownership boundaries may be breaking. Document the affected behavior, reason, compatibility impact, migration steps, and tests. Update the changelog when the change is accepted for release.

## 9. Security

Never commit passwords, tokens, private keys, or other credentials. Do not introduce automatic execution of remote content, unnecessary privilege escalation, or destructive startup behavior.

Report vulnerabilities as described in [SECURITY.md](./SECURITY.md).

## 10. Acceptance

A contribution is ready when it meets the standards above, its validation and documentation are complete, and it includes no unrelated changes.

---

**HETFS LTD.** Code for a Brighter Future.
*Familiar workflows. Native shells. Across platforms.*
