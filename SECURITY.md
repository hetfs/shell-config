# Security Policy

Shell configuration runs with your user's full permissions and can access files, environment variables, commands, and interactive sessions. Security is therefore a core requirement of HETFS Shell Config.

## 1. Scope

This policy covers vulnerabilities in the project's:

- Shell configuration files and modules.
- Setup, provisioning, and deployment scripts.
- External tool integrations.
- Automation and validation workflows.
- Documentation that recommends unsafe practices.

Vulnerabilities in the shells or third-party tools themselves should be reported to their maintainers.

## 2. Supported Versions

| Version | Security support |
|---|---|
| Latest `main` | Supported |
| Other branches and unmerged changes | Best effort |
| Older commits | Not supported |

This table will be updated when formal releases begin.

## 3. Reporting a Vulnerability

Report privately through [GitHub security advisories](https://github.com/hetfs/shell-config/security/advisories/new). **Do not** disclose an unpatched vulnerability in a public issue, pull request, or discussion.

Include where possible:

- A description of the vulnerability and its potential impact.
- The affected file, module, or script, and the commit hash.
- The affected shell, version, and operating system.
- Steps to reproduce.
- A suggested fix or mitigation.

Remove real credentials, keys, tokens, and other sensitive data from your report.

## 4. Response and Disclosure

Maintainers will review each report, determine the affected components and severity, and prepare a fix or mitigation, including tests and documentation where needed. Priority depends on severity and the availability of a safe fix.

Please allow reasonable time for this before public disclosure. An advisory may be published once a fix or mitigation is available.

## 5. Security Requirements

All contributions must meet these requirements.

### Shell startup

Normal initialization must not:

- Download or execute remote content.
- Install or update software, or clone repositories.
- Require administrative privileges.
- Perform destructive filesystem operations.
- Print secrets.
- Modify unrelated user or application configuration.

### Commands and evaluation

- Never evaluate untrusted input as shell code.
- Evaluate generated code only when required, and only from a trusted tool, such as its own shell initialization command.
- Pass arguments safely instead of building command strings.
- Check that optional tools exist before invoking them.
- Do not add writable or relative directories, such as `.`, to `PATH`.

### Environment and secrets

- Never commit credentials, tokens, passwords, or private keys.
- Keep secrets out of diagnostics, shell history, and generated files.
- Validate user-controlled environment variables before relying on them.

### Filesystem

- Never overwrite user-owned files without explicit consent and a backup.
- Validate paths before acting on them.
- Create temporary files securely, for example with `mktemp`.
- Use restrictive permissions for sensitive files.

### External integrations

Keep optional integrations isolated. A missing or incompatible tool must not break unrelated configuration.

## 6. Security Testing

Test security-sensitive changes in the native shell on the affected platforms. Cover, where relevant:

- Evaluation and command construction.
- Environment, path, and permission handling.
- Missing tools and unexpected command output.
- Overwrite protection.
- Startup without network access.
- Failure isolation.

---

**HETFS LTD.** Code for a Brighter Future.
