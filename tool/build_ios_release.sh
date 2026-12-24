#!/usr/bin/env bash
# Builds the App Store .ipa. Mac only. Full walkthrough: docs/ios_app.md
set -euo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$(uname)" != "Darwin" ]]; then
  echo "iOS apps can only be built on a Mac." >&2
  exit 1
fi

xcode_major="$(xcodebuild -version | sed -n 's/^Xcode \([0-9]*\).*/\1/p')"
if [[ -z "$xcode_major" || "$xcode_major" -lt 26 ]]; then
  echo "App Store Connect only takes builds from Xcode 26 or newer (found: ${xcode_major:-none})." >&2
  exit 1
fi

if ! grep -Eqs '^DEVELOPMENT_TEAM *= *[A-Z0-9]{10}$' ios/Flutter/Signing.xcconfig || grep -q 'XXXXXXXXXX' ios/Flutter/Signing.xcconfig; then
  echo "Put your Team ID in ios/Flutter/Signing.xcconfig (see Signing.xcconfig.example)." >&2
  exit 1
fi

if [[ ! -f ios/Runner/GoogleService-Info.plist ]] || ! grep -q 'GoogleService-Info.plist in Resources' ios/Runner.xcodeproj/project.pbxproj; then
  echo "Warning: GoogleService-Info.plist is not in the Xcode project. The app works, but gets no notifications." >&2
fi

flutter pub get --enforce-lockfile
flutter build ipa --release \
  --dart-define="API_BASE_URL=${API_BASE_URL:-https://sejbosejbo.fyi}"

ls -lh build/ios/ipa/*.ipa
