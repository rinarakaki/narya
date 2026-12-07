#!/bin/sh
# Run the black-box tests with universe levels enforced by default.
#
# Many tests use Type : Type, so their output changes when universe levels are
# enforced.  This builds Narya with -universe-levels on by default, in a build
# directory of its own, runs the tests in test/black and test/parser, and
# checks that the tests whose output changes are exactly those listed in
# universe-levels-by-default.txt.  So it fails when a test that passes with
# universe levels stops passing, and also when a listed test starts passing, so
# that the list stays current.  The other tests don't depend on the default.
#
# The build directory is new each time, because Narya reformats the test files
# in place inside it, so that a second run would see reformatted files.  Pass
# -keep to keep it, for instance to read the differences in its log.

set -eu

keep=false
if [ "${1-}" = -keep ]; then keep=true; fi

cd "$(dirname "$0")/.."
build=$(mktemp -d)
if $keep; then
  echo "Building in $build"
else
  trap 'rm -rf "$build"' EXIT
fi

# Narya tags compiled files with the commit that it is built from, which the
# build finds with git; but git can't find it from a build directory outside
# the source tree, so we pass it in, as the nix build does.  Without a commit,
# Narya never writes or loads compiled files, and the tests of them change.
GIT_COMMIT=${GIT_COMMIT:-$(git rev-parse --short=8 HEAD)}
export GIT_COMMIT

status=0
NARYA_UNIVERSE_LEVELS_BY_DEFAULT=true \
  dune build --build-dir "$build" @test/black/runtest @test/parser/runtest \
  2> "$build/log" || status=$?

# Dune reports each test whose output changes, and each other error, at a
# location in the source tree.
grep '^File "' "$build/log" | sed 's/^File "\([^"]*\)".*/\1/' | LC_ALL=C sort -u \
  > "$build/changed"
awk '!/^#/ && NF { print $1 }' test/universe-levels-by-default.txt | LC_ALL=C sort \
  > "$build/expected"

if ! diff -u "$build/expected" "$build/changed"; then
  echo "The tests that change with universe levels by default are not the ones listed in test/universe-levels-by-default.txt (- listed, + changed)."
  exit 1
fi
if [ "$status" -ne 0 ] && [ ! -s "$build/changed" ]; then
  cat "$build/log"
  exit "$status"
fi
echo "With universe levels by default, the tests change as listed in test/universe-levels-by-default.txt."
