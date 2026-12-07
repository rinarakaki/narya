#!/bin/sh
# Run the black-box tests with universe levels enforced by default.
#
# Many tests use Type : Type, so their output changes when universe levels are
# enforced.  This builds Narya with -universe-levels on by default, in a build
# directory of its own, and runs the tests in test/black and test/parser.  The
# tests whose output changes must be exactly those listed, with the reasons, in
# universe-levels-by-default.txt, and each must change exactly as recorded in
# universe-levels-by-default/, which holds the difference between the expected
# output of each of them and its output with universe levels by default, as a
# unified diff: for test/black/foo.t or test/black/foo.t/run.t, in
# black/foo.diff.  So the script fails when a test that passes with universe
# levels stops passing, when a listed test starts passing, so that the list
# stays current, and when the output of a listed test changes in any other way.
# The other tests don't depend on the default.
#
# Pass -update to record the differences as they now are, once the tests that
# change are those listed, and then review them before committing.
#
# The build directory is new each time, because Narya reformats the test files
# in place inside it, so that a second run would see reformatted files.  Pass
# -keep to keep it, for instance to read the log.

set -eu

keep=false
update=false
for arg in "$@"; do
  case "$arg" in
    -keep) keep=true ;;
    -update) update=true ;;
    *)
      echo "usage: $0 [-keep] [-update]" >&2
      exit 2
      ;;
  esac
done

cd "$(dirname "$0")/.."
recorded=test/universe-levels-by-default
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

# Dune keeps the output of each test whose output changes, to be promoted:
# recent versions in .promotion-staging, under the test's path, and older ones
# beside the test, with the suffix .corrected.
mkdir "$build/diffs"
while read -r test; do
  name=${test#test/}
  name=${name%/run.t}
  name=${name%.t}.diff
  mkdir -p "$build/diffs/${name%/*}"
  if [ -f "$build/.promotion-staging/$test" ]; then
    output="$build/.promotion-staging/$test"
  elif [ -f "$build/default/$test.corrected" ]; then
    output="$build/default/$test.corrected"
  else
    cat "$build/log"
    echo "Dune kept no output for $test."
    exit 1
  fi
  code=0
  diff -u --label "a/$test" --label "b/$test" "$test" "$output" > "$build/diffs/$name" \
    || code=$?
  if [ "$code" -ne 1 ]; then
    echo "Couldn't compare the output of $test with its expected output."
    exit 1
  fi
done < "$build/changed"

if $update; then
  rm -f "$recorded"/black/*.diff "$recorded"/parser/*.diff
  (cd "$build/diffs" && find . -name '*.diff') | while read -r name; do
    mkdir -p "$recorded/${name%/*}"
    cp "$build/diffs/$name" "$recorded/$name"
  done
  echo "Recorded in $recorded how the tests change with universe levels by default.  Review the differences before committing them."
  exit 0
fi

if ! diff -r -u "$recorded" "$build/diffs"; then
  echo "With universe levels by default, the tests listed in test/universe-levels-by-default.txt change otherwise than recorded in $recorded (- recorded, + now).  If that is intended, run $0 -update and review the differences."
  exit 1
fi
echo "With universe levels by default, the tests change as listed in test/universe-levels-by-default.txt and recorded in $recorded."
