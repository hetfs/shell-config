# shellcheck shell=bash
# =============================================================================
# options.bash
#
# SPDX-License-Identifier: MIT
#
# Interactive Bash shell options.
#
# Conservative defaults with commonly useful interactive enhancements.
# =============================================================================

# --- Conservative defaults ---------------------------------------------------

shopt -s \
  histappend \
  checkwinsize \
  cmdhist \
  no_empty_cmd_completion

# --- Interactive conveniences ------------------------------------------------

shopt -s \
  autocd \
  cdspell \
  dirspell \
  globstar
