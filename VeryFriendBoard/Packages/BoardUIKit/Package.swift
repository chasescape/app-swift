// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "BoardUIKit",
  platforms: [
    .iOS(.v15),
  ],
  products: [
    .library(
      name: "BoardUIKit",
      targets: ["BoardUIKit"]),
  ],
  dependencies: [
    .package(path: "../BoardCoreKit"),
  ],
  targets: [
    .target(
      name: "BoardUIKit",
      dependencies: ["BoardCoreKit"],
      path: "Sources"),
    .testTarget(
      name: "BoardUIKitTests",
      dependencies: ["BoardUIKit"],
      path: "Tests"),
  ])
