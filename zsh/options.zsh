# HETFS Shell Config — Zsh shell options.
# SPDX-License-Identifier: MIT

# ---------------------------------------------------------------------------
# Automatic directory changes
# ---------------------------------------------------------------------------
#
# Allow entering a directory by typing its path.
#
# Set HETFS_ZSH_AUTO_CD=0 to disable this option.

if [[ ${HETFS_ZSH_AUTO_CD-1} != 0 ]]; then
  setopt AUTO_CD
else
  unsetopt AUTO_CD
fi

# ---------------------------------------------------------------------------
# Terminal bell
# ---------------------------------------------------------------------------
#
# Disable the terminal bell.
#
# Set HETFS_ZSH_NO_BEEP=0 to retain the terminal bell.

if [[ ${HETFS_ZSH_NO_BEEP-1} != 0 ]]; then
  setopt NO_BEEP
else
  unsetopt NO_BEEP
fi

# ---------------------------------------------------------------------------
# Numeric glob sorting
# ---------------------------------------------------------------------------
#
# Sort numeric portions of filenames numerically.
#
# Set HETFS_ZSH_NUMERIC_GLOB_SORT=0 to disable numeric sorting.

if [[ ${HETFS_ZSH_NUMERIC_GLOB_SORT-1} != 0 ]]; then
  setopt NUMERIC_GLOB_SORT
else
  unsetopt NUMERIC_GLOB_SORT
fi
