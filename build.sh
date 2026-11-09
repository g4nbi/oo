#!/bin/bash
set -e
APP=PSNotif
rm -rf build
mkdir -p build/Payload/$APP.app

SDK=$(xcrun --sdk iphoneos --show-sdk-path)
swiftc -parse-as-library -O \
  -sdk "$SDK" -target arm64-apple-ios16.0 \
  Sources/*.swift \
  -o build/Payload/$APP.app/$APP

cp Info.plist build/Payload/$APP.app/Info.plist
cp Icon/*.png build/Payload/$APP.app/
printf 'APPL????' > build/Payload/$APP.app/PkgInfo

# ad-hoc sign (di-resign lagi saat sideload)
ldid -S build/Payload/$APP.app/$APP || true

cd build
zip -qry $APP.ipa Payload
echo "Done: build/$APP.ipa"
