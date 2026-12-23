# shellcheck shell=bash
# =============================================================================
# history.bash
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash history configuration.
# =============================================================================

# --- History behavior --------------------------------------------------------

HISTCONTROL='ignoreboth:erasedups'
HISTSIZE=100000
HISTFILESIZE=200000
HISTTIMEFORMAT='%F %T  '

export HISTCONTROL HISTSIZE HISTFILESIZE HISTTIMEFORMAT
