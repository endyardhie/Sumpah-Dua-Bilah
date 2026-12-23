#!/bin/sh
# Membangun APK uji: mesin versi rilis (cepat), ditandatangani kunci uji Godot di komputer ini.
# Untuk Play Store nanti dipakai kunci rilis tersendiri (Fase 6), jangan kunci uji ini.
set -e
cd "$(dirname "$0")/.."
conf="$HOME/.config/godot/editor_settings-4.7.tres"
value() { sed -n "s#^export/android/$1 = \"\(.*\)\"#\1#p" "$conf"; }
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$(value debug_keystore)"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${ANDROID_DEBUG_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(value debug_keystore_pass)"
mkdir -p build
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --export-release Android build/SumpahDuaBilah.apk
