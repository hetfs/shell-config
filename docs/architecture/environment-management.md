# Environment Management

Defines how each shell sets environment variables and `PATH`.

**Status:** Proposed

## Scope

Changes affect only the current process and its children. Startup must not persist settings, create directories, manage secrets or access the network.

## Variables

- A process-level override or inherited value wins over a HETFS default.
- Preserve empty values unless the variable's definition treats empty as unset.
- Export only what child processes need.
- Prefix project settings with `HETFS_`, and document accepted values and invalid-value behavior.
- On Windows, names are case-insensitive: `PATH` and `Path` are the same.

Alias and function precedence is separate; see [System Architecture](./architecture.md).

## PATH

- Add only approved, existing, trusted directories, using native lists or arrays where possible.
- Never add empty or relative entries. An empty POSIX entry means the current directory.
- Preserve inherited entries and their order. Report suspicious ones without rewriting them.
- Repeated initialization must not add duplicates.
- Compare literally, respecting platform case rules.
- Document why any directory is prepended.

## XDG base directories

| Variable | Default |
|---|---|
| `XDG_CONFIG_HOME` | `$HOME/.config` |
| `XDG_DATA_HOME` | `$HOME/.local/share` |
| `XDG_STATE_HOME` | `$HOME/.local/state` |
| `XDG_CACHE_HOME` | `$HOME/.cache` |

Unset, empty or relative values use the default. Preserve absolute values. Do not invent a default for `XDG_RUNTIME_DIR`. See the [XDG specification](https://specifications.freedesktop.org/basedir-spec/latest/).

## Current behavior

| Shell | Behavior | Gap |
|---|---|---|
| Bash | Interactive `.bashrc` loads environment and path modules, including Homebrew discovery | Relative XDG values are accepted |
| Zsh | `.zshenv` sets XDG defaults and adds `~/.local/bin` | Runtime validation pending |
| Fish, PowerShell, Nushell | Planned | Not implemented |

Keep `.zshenv` minimal because scripts load it too. Bash has no separate login entry point, and non-interactive Bash may use `BASH_ENV`.

## Validation

Test preservation, XDG values, `PATH` order and duplicates, child-process propagation, and repeated startup. Cover login, interactive and non-interactive contexts.

Validate native Windows, WSL, MSYS2 and Git Bash separately.

## Unresolved

- Approved `PATH` directories and their order per platform.
- A Bash login environment entry point.
- Relative `XDG_STATE_HOME` in `setup-zsh.sh` (M2-001).

## Related documents

- [Startup Lifecycle](./startup-lifecycle.md)
- [Shell and Platform Support](./shell-and-platform.md)
- [External Tool Integration](./external-tool-integration.md)
