#!/bin/bash
# 配布物を作る: dist/ProtectionIndicator.zip (アプリ) と dist/protection-indicator-script.zip (スクリプト)
set -euo pipefail
cd "$(dirname "$0")"
app=dist/ProtectionIndicator.app
rm -rf dist && mkdir dist
osacompile -o "$app" app.applescript
cp protection-indicator "$app/Contents/Resources/"
plutil -replace CFBundleIdentifier -string io.github.tigercat1124.protection-indicator "$app/Contents/Info.plist"
codesign --force --sign - "$app" # ad-hoc 署名 (Apple の公証ではない)
ditto -c -k --keepParent "$app" dist/ProtectionIndicator.zip
zip -q -X dist/protection-indicator-script.zip protection-indicator LICENSE
(cd dist && shasum -a 256 *.zip)
