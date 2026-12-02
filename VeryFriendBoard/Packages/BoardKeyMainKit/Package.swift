// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "BoardKeyMainKit",
  defaultLocalization: "zh-Hans",
  platforms: [
    .iOS(.v15),
  ],
  products: [
    .library(name: "BoardKeyMainKit", targets: ["BoardKeyMainKit"]),
  ],
  dependencies: [
    .package(path: "../BoardNetWork"),
    .package(path: "../BoardCoreKit"),
    .package(path: "../BoardUIKit"),
    .package(path: "../BoardRimeKit"),
    // .package(url: "https://github.com/michaeleisel/ZippyJSON.git", exact: "1.2.10"),
    .package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.16"),
    .package(url: "https://github.com/jpsim/Yams.git", exact: "5.0.6"),
    .package(url: "https://github.com/SnapKit/SnapKit.git", .upToNextMajor(from: "5.0.1")),
  ],
  targets: [
    .binaryTarget(
      name: "librime",
      path: "../../Frameworks/librime.xcframework"),
    .binaryTarget(
      name: "boost_atomic",
      path: "../../Frameworks/boost_atomic.xcframework"),
    .binaryTarget(
      name: "boost_filesystem",
      path: "../../Frameworks/boost_filesystem.xcframework"),
    .binaryTarget(
      name: "boost_regex",
      path: "../../Frameworks/boost_regex.xcframework"),
    .binaryTarget(
      name: "boost_system",
      path: "../../Frameworks/boost_system.xcframework"),
    .binaryTarget(
      name: "libglog",
      path: "../../Frameworks/libglog.xcframework"),
    .binaryTarget(
      name: "libleveldb",
      path: "../../Frameworks/libleveldb.xcframework"),
    .binaryTarget(
      name: "libmarisa",
      path: "../../Frameworks/libmarisa.xcframework"),
    .binaryTarget(
      name: "libopencc",
      path: "../../Frameworks/libopencc.xcframework"),
    .binaryTarget(
      name: "libyaml-cpp",
      path: "../../Frameworks/libyaml-cpp.xcframework"),
    .target(
      name: "BoardKeyMainKit",
      dependencies: [
        "BoardNetWork",
        "BoardCoreKit",
        "BoardUIKit",
        // "ZippyJSON",
        "BoardRimeKit",
        "SnapKit",
        
      ],
      path: "Sources",
      resources: [.process("Resources")]),
    .testTarget(
      name: "BoardKeyMainKitTests",
      dependencies: [
        "BoardKeyMainKit",
        "Yams",
        "BoardCoreKit",
        "BoardUIKit",
        "ZIPFoundation",
        // "ZippyJSON",
        "BoardRimeKit",
        "librime",
        "boost_atomic",
        "boost_filesystem",
        "boost_regex",
        "boost_system",
        "libglog",
        "libleveldb",
        "libmarisa",
        "libopencc",
        "libyaml-cpp",
      ],
      path: "Tests"),
  ])
