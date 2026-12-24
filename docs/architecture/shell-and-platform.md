# Shell and Platform Support

Defines the shell and environment pairs targeted by HETFS Shell Config and the criteria for recording validated support.

**Status:** Proposed

## Targets

| Shell | Minimum | Linux | WSL | macOS | Native Windows | MSYS2 | Git Bash |
|---|---|---|---|---|---|---|---|
| Bash | 4.4+ | Yes | Yes | Yes | No | Yes | Yes |
| Zsh | Not set | Yes | Yes | Yes | No | Yes | No |
| Fish | Not set | Yes | Yes | Yes | No | Yes | No |
| PowerShell | 7.0+ | Yes | Yes | Yes | Yes | No | No |
| Nushell | Not set | Yes | Yes | Yes | Yes | No | No |

**Yes** marks a target, not verified support. Implementation progress is in [Feature Parity](../PARITY.md).

### Platform notes

- macOS ships with Bash 3.2. Install Bash 4.4 or newer to use the Bash configuration.
- Windows PowerShell 5.1 is out of scope.
- WSL is validated separately from native Linux and native Windows.
- MSYS2 and Git Bash are separate environments. Validation in one does not establish support in the other.
- Native Windows targets do not imply support for MSYS2 or Git Bash.

## Validation

A shell and environment pair is **validated** only when its applicable behavior tests pass and the run is recorded.

Each record must include:

- Date and commit.
- Operating system and version.
- Shell name and version.
- Environment.
- Commands executed and exit statuses.
- Skipped tests and reasons.

A skipped test is not a pass. A result applies only to the recorded environment, shell version and commit.

No pair is currently recorded as validated.

## Unresolved

- Minimum versions for Zsh, Fish and Nushell.
- Which pairs are required for the first release.
- Where validation records will be maintained.
- Which behavior tests apply to each pair.
