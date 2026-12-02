// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "BoardCoreKit",
  platforms: [
    .iOS(.v15),
  ],
  products: [
    .library(
      name: "BoardCoreKit",
      targets: ["BoardCoreKit"]),
  ],
  dependencies: [
    .package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.16"),
    .package(url: "https://github.com/jpsim/Yams.git", exact: "5.0.6"),
  ],
  targets: [
    .target(
      name: "BoardCoreKit",
      dependencies: [
        "ZIPFoundation",
        "Yams",
      ],
      path: "Sources"),
    .testTarget(
      name: "BoardCoreKitTests",
      dependencies: ["BoardCoreKit"],
      path: "Tests"),
  ])
