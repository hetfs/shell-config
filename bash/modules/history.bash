
# shellcheck shell=bash
# =============================================================================
# history.bash
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash history configuration.
#
# Responsibilities:
#   - Provide sensible history defaults.
#   - Preserve explicitly configured history values.
#   - Export history configuration for child processes.
#
# =============================================================================

# --- History defaults --------------------------------------------------------

[[ ${HISTCONTROL+x} ]] || HISTCONTROL='ignoreboth:erasedups'
[[ ${HISTSIZE+x} ]] || HISTSIZE=100000
[[ ${HISTFILESIZE+x} ]] || HISTFILESIZE=200000
[[ ${HISTTIMEFORMAT+x} ]] || HISTTIMEFORMAT='%F %T  '

# --- Export ------------------------------------------------------------------

export HISTCONTROL
export HISTSIZE
export HISTFILESIZE
export HISTTIMEFORMAT
