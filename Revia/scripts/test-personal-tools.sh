#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tools_test_binary="$(mktemp /private/tmp/revia-tools-tests.XXXXXX)"
trap 'rm -f "$tools_test_binary"' EXIT
xcrun swiftc -module-cache-path /private/tmp/revia-swift-module-cache Revia/Core/CouponOffer.swift Revia/Core/WholesaleStore.swift Revia/Core/PersonalToolsStore.swift Tests/PersonalToolsTests.swift -o "$tools_test_binary"
"$tools_test_binary" "$PWD/Revia/Core/catalog.json"
