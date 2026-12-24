#!/bin/sh
set -e

header=$1
srcdir=$(dirname "$0")

# --git-dir ignores a repo around an unpacked tarball. The -c options let root read .git and write nothing.
source_git() {
  git -C "$srcdir" --git-dir=.git --work-tree=. --no-optional-locks \
    -c safe.directory='*' -c core.fsmonitor=false "$@" 2>/dev/null
}

# 'git describe --dirty' writes to the index even with --no-optional-locks.
if commit=$(source_git rev-parse --short HEAD) &&
  changes=$(source_git status --porcelain --untracked-files=no --ignore-submodules=untracked); then
  definition="#define BUILD_VERSION \"$commit${changes:+-dirty}-\" BUILD_DATE"
elif [ -f "$srcdir/tarball_version.h" ]; then
  definition=$(cat "$srcdir/tarball_version.h")
else
  definition="#define BUILD_VERSION BUILD_DATE"
fi

if [ "$definition" != "$(cat "$header" 2>/dev/null)" ]; then
  # A run with sudo can leave a header that only root can write.
  rm -f "$header"
  echo "$definition" >"$header"
fi
