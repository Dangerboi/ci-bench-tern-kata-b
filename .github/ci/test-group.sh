#!/bin/sh
# Runs one group of test-groups.json, or only lists its tests when the second argument is `list`.
#
#   test-group.sh <group> [list]
#
# A group with a package and prefixes runs the top-level tests of that package named Test<prefix>...; a group with a package
# alone runs the package. The group without a package (rest) runs every package no group names, then in each package that groups
# split by prefix every test no group lists (go test -skip), and bun test of the omp extension.
set -eu
cd "$(dirname "$0")/../.."
file=.github/ci/test-groups.json
group=${1:?usage: test-group.sh <group> [list]}
mode=${2:-run}
export CGO_ENABLED=0

gt() {
	if [ "$mode" = list ]; then go test -list . "$@"; else go test "$@"; fi
}

spec=$(jq -c --arg g "$group" '.groups[] | select(.name == $g)' "$file")
[ -n "$spec" ] || { echo "test-group.sh: no group named $group in test-groups.json" >&2; exit 2; }
pkg=$(printf '%s' "$spec" | jq -r '.pkg // empty')

if [ -n "$pkg" ]; then
	prefixes=$(printf '%s' "$spec" | jq -r '(.prefixes // []) | join("|")')
	if [ -n "$prefixes" ]; then
		gt "$pkg" -run "^Test(?:$prefixes)"
	else
		gt "$pkg"
	fi
	exit
fi

status=0
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
go list $(jq -r '[.groups[] | select(.pkg) | .pkg] | unique[]' "$file") >"$work/named"
# shellcheck disable=SC2046
rest=$(go list ./... | grep -vxFf "$work/named" || true)
# The runs below are independent, so they run side by side (the runner has 4 CPUs and each spends most of its time compiling and
# linking a test binary); their output is printed one after the other, in this order.
n=0
start() {
	n=$((n + 1))
	"$@" >"$work/$n.out" 2>&1 &
	eval "pid$n=$!"
}
if [ -n "$rest" ]; then
	# shellcheck disable=SC2086
	start gt $rest
fi
for p in $(jq -r '[.groups[] | select(.prefixes) | .pkg] | unique[]' "$file"); do
	all=$(jq -r --arg p "$p" '[.groups[] | select(.pkg == $p) | .prefixes[]?] | join("|")' "$file")
	start gt "$p" -skip "^Test(?:$all)"
done
if [ "$mode" != list ]; then
	start bun test internal/data/ompext
fi
i=1
while [ "$i" -le "$n" ]; do
	eval "wait \$pid$i" || status=1
	cat "$work/$i.out"
	i=$((i + 1))
done
exit "$status"
