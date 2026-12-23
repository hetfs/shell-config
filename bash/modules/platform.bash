# shellcheck shell=bash
# =============================================================================
# platform.bash
#
# SPDX-License-Identifier: MIT
#
# Detect the current platform and execution environment.
#
# Responsibilities:
#   - Identify the operating system.
#   - Detect WSL, MSYS2, Cygwin, and Git Bash environments.
#   - Expose platform information through shell variables.
#
# No external commands, network access, or filesystem modifications.
# =============================================================================

# ---------------------------------------------------------------------------
# Operating system
# ---------------------------------------------------------------------------

case ${OSTYPE-} in
  linux*)
    HETFS_OS=linux
    ;;
  darwin*)
    HETFS_OS=macos
    ;;
  msys*)
    HETFS_OS=windows
    ;;
  cygwin*)
    HETFS_OS=windows
    ;;
  *)
    HETFS_OS=unknown
    ;;
esac

# ---------------------------------------------------------------------------
# Execution environment
# ---------------------------------------------------------------------------

HETFS_ENVIRONMENT=native

case ${OSTYPE-} in
  msys*)
    HETFS_ENVIRONMENT=msys2
    ;;
  cygwin*)
    HETFS_ENVIRONMENT=cygwin
    ;;
  linux*)
    if [[ -n ${WSL_INTEROP-} ||
          -n ${WSL_DISTRO_NAME-} ||
          -n ${WSLENV-} ]]; then
      HETFS_ENVIRONMENT=wsl
    elif [[ -r /proc/sys/kernel/osrelease ]]; then
      IFS= read -r __hetfs_kernel_release \
        < /proc/sys/kernel/osrelease || :
      if [[ ${__hetfs_kernel_release,,} == *microsoft* ]]; then
        HETFS_ENVIRONMENT=wsl
      fi
      unset __hetfs_kernel_release
    fi
    ;;
esac

# Git Bash runs on MSYS but can be distinguished by its environment.
if [[ ${OSTYPE-} == msys* &&
      -n ${MSYSTEM-} &&
      ${MSYSTEM} == * ]]; then
  case ${MSYSTEM} in
    MINGW*|UCRT*|CLANG*)
      HETFS_ENVIRONMENT=git-bash
      ;;
  esac
fi

# ---------------------------------------------------------------------------
# Export platform information
# ---------------------------------------------------------------------------

export HETFS_OS
export HETFS_ENVIRONMENT
