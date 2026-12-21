#!/bin/sh
# Gives every tracked file and folder of a clean checkout a modification time taken from its object id.
#
#   stamp-mtimes.sh
#
# go test reuses a package's cached result only while the files its test process opened keep their size, mode and modification
# time (cmd/go: hashOpen, hashStat), and a checkout gives every file the time of the checkout. With the time a function of the
# content, a file that did not change between two runs looks the same to Go in both, and one that changed looks different.
# A folder's time comes from its tree id (Go hashes the entries of a folder a test lists).
# The time is 1980-01-01 plus the first 30 bits of the id in seconds, so it stays in the past: go test refuses to cache a result
# that read a file modified less than two seconds ago, and a time in the future counts as that.
# The checkout's own .git gets a fixed time too: tests stat it when they look for the repository around them, and git itself touches
# it as the job goes on (run nothing that writes to the repository after this).
# Run it on a clean checkout only; a modified file would keep its old time.
set -eu
cd "$(git rev-parse --show-toplevel)"
{
	git ls-tree -r -t -z HEAD
	printf '040000 tree %s\t.\0' "$(git rev-parse 'HEAD^{tree}')"
} | perl -0ne '
	END { utime(undef, 315532800, ".git") }
	chomp;
	# <mode> <type> <id>\t<path>; links and submodules keep the time they have.
	next unless /^(\d+) (blob|tree) ([0-9a-f]+)\t(.*)$/s;
	next if $1 eq "120000";
	utime(undef, 315532800 + (hex(substr($3, 0, 8)) & 0x3fffffff), $4) or warn "stamp-mtimes: $4: $!\n";
'
