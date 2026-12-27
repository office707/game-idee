#!/usr/bin/env bash
# Imports, starts and exports the project without a window. Any engine error fails the check.
set -euo pipefail
cd "$(dirname "$0")/.."
log=$(mktemp)

step() {
	echo "== $1"; shift
	"$@" 2>&1 | tee "$log"
	if grep -qE '(^|[^A-Z])(SCRIPT |USER |SHADER )?ERROR:|Parse Error' "$log"; then
		echo "Fehler gefunden, siehe oben."; exit 1
	fi
}

godot --headless --import >/dev/null 2>&1 || true
step "Import" godot --headless --import
step "Start" godot --headless --fixed-fps 60 --quit-after 120
if [ -f tests/run_tests.gd ]; then
	step "Tests" godot --headless --fixed-fps 60 --script res://tests/run_tests.gd
fi
rm -rf build/web && mkdir -p build/web
step "Web-Export" godot --headless --export-release Web build/web/index.html
test -s build/web/index.wasm && test -s build/web/index.pck
echo "Alles in Ordnung."
