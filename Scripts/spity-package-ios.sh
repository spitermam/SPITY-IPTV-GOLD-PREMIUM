#!/bin/bash
# Package the unsigned iOS device build for local signing. No credentials,
# downloads, uploads, entitlement changes or signing occur here.
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: bash Scripts/spity-package-ios.sh /path/to/Lume.app /path/to/SPITY-unsigned.ipa" >&2
    exit 2
fi
app="$1"
output="$2"
[[ -d "$app" && "$app" == *.app ]] || { echo "Expected an iOS .app directory." >&2; exit 2; }
[[ "$output" == *.ipa && ! -e "$output" ]] || { echo "Expected a new .ipa path." >&2; exit 2; }
[[ "$(uname -s)" == Darwin ]] || { echo "Requires macOS." >&2; exit 2; }

plist="$app/Info.plist"
platform=$(/usr/libexec/PlistBuddy -c 'Print DTPlatformName' "$plist")
[[ "$platform" == iphoneos ]] || { echo "Not an iPhoneOS device build." >&2; exit 1; }
exe=$(/usr/libexec/PlistBuddy -c 'Print CFBundleExecutable' "$plist")
[[ -n "$exe" && "$exe" != */* && -f "$app/$exe" ]] || { echo "App executable missing or invalid." >&2; exit 1; }
/usr/bin/lipo -archs "$app/$exe" | grep -qw arm64
[[ ! -e "$app/embedded.mobileprovision" ]] || { echo "Refusing an already provisioned app." >&2; exit 1; }

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
/usr/bin/ditto "$app" "$stage/Payload/$(basename "$app")"
/usr/bin/ditto -c -k --keepParent "$stage/Payload" "$stage/package.ipa"
/usr/bin/unzip -tq "$stage/package.ipa"
[[ ! -e "$output" ]] || { echo "Output already exists." >&2; exit 2; }
# -n prevents accidental overwriting if a file appears during packaging.
/bin/mv -n "$stage/package.ipa" "$output"
[[ ! -e "$stage/package.ipa" && -f "$output" ]] || { echo "Output was not created." >&2; exit 1; }
/usr/bin/shasum -a 256 "$output"
echo "Unsigned IPA created. It must be signed for a device before installation."
