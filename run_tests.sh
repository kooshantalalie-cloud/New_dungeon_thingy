#!/usr/bin/env bash
# Run the Dungeon Daddy test suite headless.
# Usage:  ./run_tests.sh            (expects `godot` on PATH)
#         GODOT=/path/to/godot ./run_tests.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
GODOT="${GODOT:-godot}"

if ! command -v "$GODOT" >/dev/null 2>&1; then
	echo "Godot binary not found (looked for: $GODOT)."
	echo "Install Godot 4.4 or set GODOT=/path/to/godot."
	exit 127
fi

echo "==> Importing project (first run generates the .godot cache)..."
# --import can return non-zero on some builds while still generating the cache.
"$GODOT" --headless --path "$DIR" --import >/dev/null 2>&1 || true

echo "==> Running tests..."
exec "$GODOT" --headless --path "$DIR" --script res://tests/test_runner.gd
