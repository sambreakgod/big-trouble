#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$GODOT_HOME/data" XDG_CACHE_HOME="$GODOT_HOME/cache" XDG_CONFIG_HOME="$GODOT_HOME/config"
export PATH="$GODOT_HOME:$PATH"
godot --version | grep '^4\.3\.stable'
mkdir -p build
touch build/.gdignore
godot --headless --editor --quit
scratch="$(mktemp -d)"
XDG_DATA_HOME="$scratch" timeout 90 godot --headless --script tests/smoke.gd 2>&1 | tee "$scratch/results"
grep -q "^PASS Dodging the marked area avoids damage" "$scratch/results"
if grep -Eq "SCRIPT ERROR|^ERROR:" "$scratch/results"; then exit 1; fi
godot --headless --export-release Web build/index.html
test -s build/index.wasm && test -s build/index.pck
