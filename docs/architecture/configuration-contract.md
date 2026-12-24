# Configuration Contract

Defines the guarantees every shell implementation gives its users.

**Status:** Proposed. MUST and MUST NOT mark requirements, not verified behavior.

## Ownership

Shell Config MUST NOT silently modify or delete configuration owned by the user, an application or the platform. Using a file does not transfer ownership. See [Repository Boundaries](./repository-boundaries.md).

## Precedence

`HETFS_CONFIG_PRECEDENCE` governs alias and function conflicts. It is set before affected modules load.

| Value | Behavior |
|---|---|
| `user` or unset | Keep user definitions |
| `hetfs` | HETFS definitions replace conflicts |
| Invalid | Warn and use `user` |

It does not govern environment variables or stop HETFS names from shadowing executables.

## Startup

Startup MUST NOT:

- Install, update, download or deploy.
- Create configuration directories.
- Require network access or elevated privileges.
- Modify persistent application or system settings.

Non-interactive sessions MUST NOT load interactive features or print unexpected output. Scripts MUST NOT depend on interactive setup.

## Failures

- A required failure MUST be reported.
- An optional failure MUST NOT block unrelated configuration.
- A missing optional tool is skipped quietly.
- Messages MUST NOT expose secrets, and exit statuses are preserved.

## Deployment

Any deployment tool MUST write only declared Shell Config assets, check for conflicts first, never silently overwrite unmanaged or modified files, and document recovery.

## Unresolved

- Whether `local.bash`, which loads last, may override `hetfs` precedence.
- Whether `setup-zsh.sh` counts as deployment and meets the rules above.

## Related documents

- [Startup Lifecycle](./startup-lifecycle.md)
- [Module Design](./module-design.md)
- [Environment Management](./environment-management.md)
- [External Tool Integration](./external-tool-integration.md)
