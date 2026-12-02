// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "BoardEntryiOS",
  platforms: [
    .iOS(.v15),
  ],
  products: [
    .library(
      name: "BoardEntryiOS",
      targets: ["BoardEntryiOS"]),
  ],
  dependencies: [
    .package(url: "https://github.com/relatedcode/ProgressHUD.git", exact: "14.1.0"),
    .package(path: "../BoardUIKit"),
    .package(path: "../BoardCoreKit"),
    .package(path: "../BoardRimeKit"),
    .package(path: "../BoardKeyMainKit"),
  ],
  targets: [
    .target(
      name: "BoardEntryiOS",
      dependencies: [
        "ProgressHUD",
        "BoardUIKit",
        "BoardCoreKit",
        "BoardKeyMainKit",
        .product(name: "BoardRimeKit", package: "BoardRimeKit"),
      ],
      path: "Sources",
      resources: [.process("Resources")]
    ),
  ])
