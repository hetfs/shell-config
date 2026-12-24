# HETFS Shell Config — core Zsh options.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Option controls
# ---------------------------------------------------------------------------
#
# HETFS enables these defaults unless the corresponding variable is set to 0.
#
# HETFS_ZSH_AUTO_CD=0
# HETFS_ZSH_NO_BEEP=0
# HETFS_ZSH_NUMERIC_GLOB_SORT=0
#
# Values other than 0 retain the HETFS default.
# Users can override these options in configuration loaded after this module.

# ---------------------------------------------------------------------------
# Automatic directory navigation
# ---------------------------------------------------------------------------

if [[ ${HETFS_ZSH_AUTO_CD-1} != 0 ]]; then
  setopt AUTO_CD
else
  unsetopt AUTO_CD
fi

# ---------------------------------------------------------------------------
# Terminal bell
# ---------------------------------------------------------------------------

if [[ ${HETFS_ZSH_NO_BEEP-1} != 0 ]]; then
  setopt NO_BEEP
else
  unsetopt NO_BEEP
fi

# ---------------------------------------------------------------------------
# Numeric glob sorting
# ---------------------------------------------------------------------------

if [[ ${HETFS_ZSH_NUMERIC_GLOB_SORT-1} != 0 ]]; then
  setopt NUMERIC_GLOB_SORT
else
  unsetopt NUMERIC_GLOB_SORT
fi
