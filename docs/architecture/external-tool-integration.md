# External Tool Integration

Defines how shells integrate optional external applications.

**Status:** Proposed

## Ownership

Shell Config owns discovery, initialization, wrappers and disable controls. Applications keep their installation, updates, configuration, themes, plugins and data. See [Repository Boundaries](./repository-boundaries.md).

## Integration contract

Every integration must:

- Be optional, native to its shell and limited to applicable contexts.
- Check for the executable and any required capability.
- Have a disable control, such as `HETFS_BASH_DISABLE_FZF=1`.
- Be safe to source repeatedly, and record success only after it succeeds.
- Fail without blocking core configuration or other integrations.
- Never install, download or use the network at startup.
- Evaluate only output from the installed tool, never untrusted or remote code.
- Document supported shells, requirements and limitations.

## Commands and wrappers

- Use aliases for simple substitutions and functions for logic.
- Wrappers preserve arguments, streams and exit status.
- Overriding a native command needs a documented reason and a test.
- Aliases and functions follow [configuration precedence](./configuration-contract.md).

## Current implementation

| Shell | Integrations | Status |
|---|---|---|
| Bash | fzf, Zoxide, Starship | Validation pending |
| Zsh | fzf, Zoxide, Starship, plugins | Validation pending |
| Fish, PowerShell, Nushell | None | Planned |

Zsh plugins update only through `zplugin-update`.

## Testing

Test each integration for a missing executable, failed initialization, disable control, repeated sourcing and existing user definitions. A failed prompt must leave a usable fallback.

## Known gaps

- Zoxide modules syntax-check generated code before evaluation; fzf and Starship modules do not.
- No diagnostic contract is defined.

## Related documents

- [Environment Management](./environment-management.md)
- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-and-platform.md)
