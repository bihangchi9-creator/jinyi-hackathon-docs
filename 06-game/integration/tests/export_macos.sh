#!/bin/bash
# Local competition package. Run from the project root with an unused output directory.
set -euo pipefail
if [ "$#" != 2 ]; then
    echo "Usage: bash integration/tests/export_macos.sh TEMPLATE_AND_LICENSE_DIR NEW_OUTPUT_DIR" >&2
    exit 2
fi
template=$(cd "$1" && pwd)
for file in macos.zip LICENSE.txt COPYRIGHT.txt; do test -s "$template/$file"; done
test "$(shasum -a 256 "$template/macos.zip" | cut -d ' ' -f 1)" = 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792
test "$(godot --version | cut -d . -f1-4)" = "4.7.2.stable"
test -f Main.tscn
version=$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)
test -n "$version"
grep -Fqx "application/short_version=\"$version\"" export_presets.cfg
grep -Fqx "application/version=\"$version\"" export_presets.cfg
mkdir "$2"
out=$(cd "$2" && pwd)
app="$out/余烬.app"
src="$out/src"
mkdir "$src"
# Only include the runtime tree. Keep the local preset with the relative template path out of Git.
rsync -a --exclude player/traveller --exclude 'integration/embers/jiashen/0[1-5].png*' --exclude 'integration/embers/ui/signature_print.png*' --exclude 'integration/embers/jiashen/voices/bell_*.ogg*' --exclude 'integration/embers/jiashen/voices/tomorrow.ogg*' --exclude models/warden --exclude models/shuran_cast --exclude private --exclude .DS_Store --exclude tests --exclude layout --exclude '*.md' \
    project.godot export_presets.cfg Main.tscn player world integration audio details models props gameplay ui "$src/"
cp "$template/macos.zip" "$out/macos.zip"
printf '\ncustom_template/release="../macos.zip"\n' >> "$src/export_presets.cfg"
godot --headless --path "$src" --import > "$out/import.log" 2>&1
if grep -m 4 'ERROR:' "$out/import.log"; then exit 3; fi
godot --headless --path "$src" --export-release Tianyi "$app" > "$out/export.log" 2>&1
if grep -m 4 'ERROR:' "$out/export.log"; then exit 4; fi
resources="$app/Contents/Resources"
test "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$version"
test "$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")" = "$version"
cp "$template/LICENSE.txt" "$resources/Godot-License.txt"
cp "$template/COPYRIGHT.txt" "$resources/Godot-Copyright.txt"
cp "$src/integration/embers/SOURCES.txt" "$resources/余烬-Sources.txt"
mkdir "$resources/Fonts"
cp "$src"/integration/embers/ui/fonts/*.txt "$resources/Fonts/"
test -s "$resources/icon.icns"
iconutil --convert iconset "$resources/icon.icns" --output "$out/Tianyi.iconset"
test -s "$out/Tianyi.iconset/icon_512x512@2x.png"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --deep --strict "$app"
runner="$app/Contents/MacOS/$(plutil -extract CFBundleExecutable raw "$app/Contents/Info.plist")"
file "$runner"
"$runner" --headless --quit-after 65 -- --no-save > "$out/start.log" 2>&1
"$runner" --headless --quit-after 65 -- --lite --no-save >> "$out/start.log" 2>&1
if grep -m 4 'ERROR:' "$out/start.log"; then exit 5; fi
# Keep the optional no-save session separate from the signed application and its save slot.
bundle="$out/pack"
mkdir "$bundle"
ditto "$app" "$bundle/余烬.app"
cp "$src/integration/embers/SOURCES.txt" "$bundle/来源与许可.txt"
start="$bundle/从头录制（不读写存档）.command"
cat > "$start" <<'RECORD'
#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec /usr/bin/open -n "$PWD/余烬.app" --args -- --no-save
RECORD
chmod 755 "$start"
ditto -c -k "$bundle" "$out/余烬-macOS.zip"
(cd "$out" && shasum -a 256 余烬-macOS.zip > sha256.txt)
du -sh "$app" "$out/余烬-macOS.zip"
