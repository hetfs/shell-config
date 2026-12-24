# System Architecture

Defines the boundaries and rules every HETFS Shell Config implementation must follow.

**Status:** Proposed. A requirement here is not evidence of implementation.

## Shell scope

Listed in development order. Bash and Zsh must meet their milestones before the others start.

| Shell | Minimum version | Status |
|---|---|---|
| Bash | 4.4+ | In progress |
| Zsh | Not set | In progress |
| Fish | Not set | Planned |
| PowerShell | 7.0+ | Planned |
| Nushell | Not set | Planned |

Windows PowerShell 5.1 is out of scope. Platform support is validated per shell; see [Shell and Platform Support](./shell-and-platform.md).

## Ownership

Shell Config owns shell-side startup, environment and `PATH`, aliases and functions, history, completion, key bindings, prompt and tool initialization, diagnostics, tests and docs.

It does not own OS or package provisioning, application installation or configuration, PowerShell profile management, or dotfiles. See [Repository Boundaries](./repository-boundaries.md).

## Design rules

- Each shell has a top-level directory, native code and native tests under `tests/<shell>/`.
- No shell loads another's code. No shared runtime, registry or synchronization.
- Core configuration must not depend on optional tools.
- Optional integrations are independent, and their failure is isolated.
- Modules declare prerequisites and failure behavior, with no circular or side-effect dependencies.
- Initialization is marked successful only after it succeeds.

## Startup and security

- Startup must not install, download, deploy, create directories, require a network or modify other applications' settings.
- Deployment and validation stay separate from startup.
- Never execute untrusted input, expose secrets or require unnecessary privileges.
- Report required failures and preserve unrelated exit statuses.

## Precedence

`HETFS_CONFIG_PRECEDENCE` is set before modules load.

| Value | Behavior |
|---|---|
| `user` or unset | Keep user aliases and functions |
| `hetfs` | HETFS definitions replace conflicts |
| Invalid | Warn and use `user` |

It does not protect external executable names from being shadowed.

## Validation

Each shell needs a native syntax check and behavior tests. Claim a pass only for tests actually run, recording shell, platform, command and result. Set performance targets from measurements.

## Unresolved

- Does `local.bash` override `HETFS_CONFIG_PRECEDENCE=hetfs`?
- Which PowerShell integration belongs here rather than in [HETFS PowerShell Profile](https://github.com/hetfs/powershell-profile)?
- Minimum versions for Zsh, Fish and Nushell.

## Related documents

- [Configuration Contract](./configuration-contract.md)
- [Module Design](./module-design.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [External Tool Integration](./external-tool-integration.md)
- [Feature Parity](../PARITY.md)
