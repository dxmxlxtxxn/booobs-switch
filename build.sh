#!/bin/bash
# build.sh UNITY_EDITOR GAME_DATA STRUCTS_DUMP WORK [icon.jpg]      (Git Bash on Windows)
#   UNITY_EDITOR  folder of Unity 2021.3.5f1 that contains Data, with Android support
#   GAME_DATA     BOOOOOOOOOOBS_Data of your Linux copy
#   STRUCTS_DUMP  2021.3.5f1.dump from the TypeTreeDumps project
#   WORK          a new folder with a short path and no spaces; WORK/sd is what goes on the card
# The result contains the game: private use only.
set -e
[ $# -ge 4 ] || { sed -n '2,7p' "$0"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"; E="$1"; G="$2"; W="$4"; ICON="$5"; [ -n "$ICON" ] && ICON="$(realpath "$ICON")"
NX=4f43e17; GLES=1bb9126                                   # the versions the patches were made for
mkdir -p "$W/shaders" "$W/data" "$W/data_es"; W="$(cygpath -m "$(realpath "$W")")"; cp "$3" "$W/shaders/structs.dump"

echo "== tools"
get() { [ -d "$W/$1" ] && return; git -c core.autocrlf=false clone -q "https://github.com/dxmxlxtxxn/$1" "$W/$1"; (cd "$W/$1"; git config core.autocrlf false; git checkout -q "$2"; git apply "$HERE/patches/$1.patch"); }
get nx-unity $NX; get unity-gles-convert $GLES; T="$W/unity-gles-convert"

echo "== shaders"
for f in "$G"/globalgamemanagers "$G"/level* "$G"/*.assets "$G"/Resources/unity_builtin_extra; do case "$f" in *.resS) ;; *) cp "$f" "$W/data/";; esac; done
python "$T/convert_shaders.py" "$W/shaders/structs.dump" "$W/data" "$W/data_es"

echo "== scripts (several minutes)"
GENERICS= EXTRA_TYPES="$HERE/extra_types.txt" sh "$T/il2cpp.sh" "$E" "$G" "$W"

echo "== data"
S="$W/sd/booobs"; mkdir -p "$S/lib" "$S/root/data/files" "$S/root/data/cache" "$S/root/data/obb" "$W/sd/switch"
cp -r "$W/nx-unity/sd-template/nunholy/root" "$S/"
python "$T/make_data.py" "$E" "$G" "$W" "$W/base.apk"; mv "$W/base.apk" "$S/root/app/base.apk"
cp -r "$W/il2data" "$S/il2cpp_data"
cp "$W/lib/libil2cpp.stripped.so" "$S/lib/libil2cpp.so"; cp "$E/Data/PlaybackEngines/AndroidPlayer/Variations/il2cpp/Release/Libs/arm64-v8a/libunity.so" "$S/lib/"

echo "== program"
cp "$HERE/app-booobs.mk" "$W/nx-unity/"; if [ -n "$ICON" ]; then cp "$ICON" "$W/nx-unity/booobs.jpg"; else echo "NO_ICON := 1" >> "$W/nx-unity/app-booobs.mk"; fi
APP=booobs LINES_MAX=5 sh "$W/nx-unity/build.sh" "$W/imports.txt"; cp "$W/nx-unity/booobs.nro" "$W/sd/switch/"
echo "done: copy the contents of $W/sd to the root of the card"
