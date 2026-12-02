#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
TEST_BINARY="$(mktemp /private/tmp/revia-model-tests.XXXXXX)"
trap 'rm -f "$TEST_BINARY"' EXIT
for test_source in Tests/WholesaleStoreTests.swift Tests/AddressBookTests.swift Tests/ProductSearchTests.swift Tests/OrderLifecycleTests.swift; do
    xcrun swiftc -D REVIA_COMMERCE -module-cache-path /private/tmp/revia-swift-module-cache Revia/Core/CouponOffer.swift Revia/Core/WholesaleStore.swift Revia/Core/ProductSearch.swift Revia/Core/ViewModels.swift "$test_source" -o "$TEST_BINARY"
    "$TEST_BINARY" "$PWD/Revia/Core/catalog.json"
done
