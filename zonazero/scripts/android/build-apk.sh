#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

pnpm build
rm -rf android/app/src/main/assets/www
mkdir -p android/app/src/main/assets/www
cp -R dist/. android/app/src/main/assets/www/

gradle --no-daemon --stacktrace -p android assembleRelease
mkdir -p builds
cp android/app/build/outputs/apk/release/app-release.apk builds/ZonaZero3D.apk
sha256sum builds/ZonaZero3D.apk | tee builds/ZonaZero3D.apk.sha256
printf 'APK: %s\n' "$ROOT/builds/ZonaZero3D.apk"
