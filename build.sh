#!/bin/bash
# 配布用の dist/ProtectionIndicator.zip を作る
set -euo pipefail
cd "$(dirname "$0")"
app=dist/ProtectionIndicator.app
rm -rf dist && mkdir dist
osacompile -o "$app" app.applescript
cp protection-indicator "$app/Contents/Resources/"
plutil -replace CFBundleIdentifier -string io.github.tigercat1124.protection-indicator "$app/Contents/Info.plist"
codesign --force --sign - "$app" # ad-hoc 署名 (Apple の公証ではない)
ditto -c -k --keepParent "$app" dist/ProtectionIndicator.zip
(cd dist && shasum -a 256 ProtectionIndicator.zip)
