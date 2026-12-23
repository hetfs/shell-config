# Changelog

All notable changes to HETFS Shell Config are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Modular, native configuration foundations for Bash and Zsh.
- Provisioning scripts for shell-specific setup, kept separate from shell startup.
- Initial Zsh startup regression tests.
- Architecture documentation for shell support, repository boundaries, configuration ownership, and startup behavior.
- Contribution guidelines and a security policy.

### Security

- Defined startup safety requirements: normal initialization must not install software or depend on network access.
- Defined security expectations for shell modules, provisioning scripts, and optional integrations.
