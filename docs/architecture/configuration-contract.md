# Configuration Contract

Defines the guarantees every shell implementation gives its users.

**Status:** Proposed. MUST and MUST NOT describe requirements, not verified behavior.

## Ownership

| Layer | Owner | Rule |
|---|---|---|
| Managed modules | HETFS | Maintained by the project |
| Existing definitions and settings | User | Preserved by default |
| `local.bash`, `local.zsh` | User | MUST NOT be overwritten or regenerated |

Shell Config MUST NOT silently modify configuration owned by a user, application, or platform.

Using a user-owned file does not transfer ownership to HETFS.

## Precedence

`HETFS_CONFIG_PRECEDENCE` governs only aliases and functions that exist before HETFS modules load.

| Value | Behavior |
|---|---|
| `user` or unset | Keep existing definitions |
| `hetfs` | Replace conflicts |
| Invalid | Warn and use `user` |

The setting does not govern environment variables, shell options, or the final local configuration stage.

The local configuration file loads after all HETFS modules and overrides their definitions under either precedence value.

- Bash: `${XDG_CONFIG_HOME:-$HOME/.config}/bash/local.bash`
- Zsh: `${ZDOTDIR:-$HOME/.config/zsh}/local.zsh`

A missing local file is skipped silently. A local file that fails to load MUST be reported.

## Startup

Startup MUST NOT:

- Install, update, download, or deploy software or configuration.
- Create configuration directories.
- Require network access or elevated privileges.
- Change persistent application or system settings.

Non-interactive sessions MUST NOT load interactive features or print unexpected output.

Scripts MUST NOT depend on interactive setup.

## Failures

- Required failures MUST be reported.
- Optional failures MUST NOT block unrelated configuration.
- Missing optional tools MUST be skipped quietly.
- Messages MUST NOT expose secrets.
- Diagnostics MUST NOT change the exit status of unrelated commands.

## Deployment

Deployment MUST:

- Write only declared HETFS-owned assets.
- Check for conflicts before modifying existing files.
- Never silently overwrite unmanaged or modified files.
- Never overwrite or regenerate user-owned local configuration files.
- Document recovery procedures for deployment failures.

## Related documents

- [Startup Lifecycle](./startup-lifecycle.md)
- [Repository Boundaries](./repository-boundaries.md)
