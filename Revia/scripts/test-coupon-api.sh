#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
api_check_dir="$(mktemp -d /private/tmp/revia-api-checks.XXXXXX)"
trap 'rm -rf "$api_check_dir"' EXIT
mkdir -p "$api_check_dir/Sources/Checks"
cp Revia/Core/CouponAPI.swift Revia/Core/CouponOffer.swift Revia/Core/WholesaleStore.swift Revia/Core/ViewModels.swift Revia/Core/ProductSearch.swift Tests/CouponAPITests.swift "$api_check_dir/Sources/Checks/"
cat > "$api_check_dir/Package.swift" <<'PACKAGE'
// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "ReviaAPIChecks", platforms: [.macOS(.v12)], dependencies: [.package(url: "https://github.com/krzyzanowskim/CryptoSwift.git", exact: "1.10.0")], targets: [.executableTarget(name: "Checks", dependencies: [.product(name: "CryptoSwift", package: "CryptoSwift")])])
PACKAGE
swift run --package-path "$api_check_dir" --scratch-path /private/tmp/revia-api-check-build Checks "$@"
