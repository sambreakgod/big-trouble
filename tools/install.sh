#!/usr/bin/env bash
set -euo pipefail
mkdir -p "${GODOT_HOME:?Set GODOT_HOME to a dedicated tools folder}"
cd "$GODOT_HOME"
base=https://github.com/godotengine/godot-builds/releases/download/4.3-stable
while read -r digest file; do
  if ! echo "$digest  $file" | sha512sum -c --status; then
    curl -fSL --retry 3 "$base/$file" -o "$file"
    echo "$digest  $file" | sha512sum -c -
  fi
done <<'SUMS'
476366caf0fd45a8f24136cf9cf1dc0bc2b96f7c82d53e5f82200b55aefd07b286d283fd6f1ce29e0de70648c5a51d3b12f96c6d4fafd4e8c4878ecda6406d6a  Godot_v4.3-stable_export_templates.tpz
fd52bb4ba8acc30ca5accd1c566d470ad7282f891ccc0995dfafabcf92bcf76280ce182bf9d80ebd885f3ed2165d01e1fc3f2928436b15498dfbd98656c2a45a  Godot_v4.3-stable_linux.x86_64.zip
SUMS
unzip -oq Godot_v4.3-stable_linux.x86_64.zip
ln -sf Godot_v4.3-stable_linux.x86_64 godot
mkdir -p data/godot/export_templates/4.3.stable
unzip -joq Godot_v4.3-stable_export_templates.tpz 'templates/web_nothreads_*.zip' -d data/godot/export_templates/4.3.stable
