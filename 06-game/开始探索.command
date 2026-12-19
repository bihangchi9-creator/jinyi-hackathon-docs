#!/bin/bash
set -eu
cd "$(dirname "$0")"
if command -v godot >/dev/null; then
    engine=$(command -v godot)
else
    bundle=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.URLForApplicationWithBundleIdentifier("org.godotengine.godot").path.js' 2>/dev/null || true)
    engine="$bundle/Contents/MacOS/Godot"
fi
if ! test -x "$engine"; then
    echo "请先安装 Godot 4.7.2 Standard"
    exit 1
fi
if ! test -d .godot/imported; then
    "$engine" --headless --path . --import
fi
exec "$engine" --path . "$@"
