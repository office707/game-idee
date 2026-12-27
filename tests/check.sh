#!/usr/bin/env bash
# Imports, starts and exports the project without a window. Any engine error fails the check.
set -euo pipefail
cd "$(dirname "$0")/.."
logs=$(mktemp -d)
failed=0

run() { # name, command ...
	local log="$logs/$1.log"; shift
	"$@" >"$log" 2>&1 || echo "ERROR: exit code $?" >>"$log"
}

report() {
	local name
	for name in "$@"; do
		echo "== $name"; cat "$logs/$name.log"
		if grep -qE '(^|[^A-Z])(SCRIPT |USER |SHADER )?ERROR:|Parse Error' "$logs/$name.log"; then
			failed=1
		fi
	done
	if [ "$failed" = 1 ]; then
		echo "Fehler gefunden, siehe oben."; exit 1
	fi
}

godot --headless --import >/dev/null 2>&1 || true
run import godot --headless --import
report import

# These do not depend on each other. The export waits, because it writes to the project's cache.
run start godot --headless --fixed-fps 60 --quit-after 120 &
run collecting godot --headless --fixed-fps 60 --script res://tests/run_tests.gd -- collecting &
run economy godot --headless --fixed-fps 60 --script res://tests/run_tests.gd -- economy &
wait
report start collecting economy

rm -rf build/web && mkdir -p build/web
run export godot --headless --export-release Web build/web/index.html
report export
test -s build/web/index.wasm && test -s build/web/index.pck
echo "Alles in Ordnung."
