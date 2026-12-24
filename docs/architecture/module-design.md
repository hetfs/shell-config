# Module Design

Defines how to divide, load and test shell modules.

**Status:** Proposed

## Structure

- Bash modules live in `bash/modules/`, Zsh modules in `zsh/`.
- Fish, PowerShell and Nushell layouts are not yet defined.
- Tests live in `tests/<shell>/`.
- Modules use native loading. No shell loads another's code.

## Module contract

Each module has one primary responsibility. Split it when parts become unrelated or hard to test.

Document anything that applies:

- Purpose and dependencies
- Execution context and platforms
- Side effects on variables, `PATH`, commands, hooks and options
- Required or optional status
- Controls and failure behavior

## Loading

1. Core modules: environment, platform, options and essentials.
2. Optional features and integrations.
3. Interactive behavior, such as prompt and completion.

Actual order belongs in [Startup Lifecycle](./startup-lifecycle.md).

| Type | On failure |
|---|---|
| Required | Report it and stop initialization |
| Optional | Report or skip it, then continue |

## Rules

- Declare dependencies. Never rely on undocumented load order or side effects.
- No circular dependencies, and core never depends on optional tools.
- Repeated sourcing must not duplicate hooks, bindings or `PATH` entries.
- Record success only after initialization succeeds.
- Keep non-interactive startup silent.

## Testing

Test each module for syntax, missing dependencies, failure handling and repeated sourcing. Claim a pass only for tests actually run.

## Unresolved

- Which modules are required in each shell.
- How users request diagnostics.

## Related documents

- [Configuration Contract](./configuration-contract.md)
- [Environment Management](./environment-management.md)
- [External Tool Integration](./external-tool-integration.md)
