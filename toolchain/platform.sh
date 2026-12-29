#!/bin/sh
# Report the prerequisites that mise cannot install. A difference is a warning: it may change results, not whether it works.
set -eu
. "$(dirname "$0")/platform.pin"
command -v xcodebuild >/dev/null && xcodebuild -version >/dev/null 2>&1 || { echo "error: Xcode is not installed or not selected (xcode-select)" >&2; exit 1; }
check() {
  echo "$1: $2"
  [ "$2" = "$3" ] || echo "warning: the recorded evidence used $1 $3" >&2
}
echo "macOS: $(sw_vers -productVersion) ($(sw_vers -buildVersion))"
check arch "$(uname -m)" "$PLATFORM_ARCH"
check Xcode "$(xcodebuild -version | awk '/Build version/ {print $3}')" "$PLATFORM_XCODE"
check SDK "$(xcrun --sdk macosx --show-sdk-version)" "$PLATFORM_SDK"
echo "linker: $(xcrun ld -v 2>&1 | head -1)"
