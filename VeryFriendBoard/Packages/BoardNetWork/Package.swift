// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BoardNetWork",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "BoardNetWork",
            targets: ["BoardNetWork"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.8.0")),
        .package(url: "https://github.com/krzyzanowskim/CryptoSwift.git", .upToNextMajor(from: "1.8.0")),
        .package(path: "../BoardCoreKit"),
    ],
    targets: [
        .target(
            name: "BoardNetWork",
            dependencies: [
                "Alamofire",
                "CryptoSwift",
                "BoardCoreKit",
            ],
            path: "Sources"
        ),
    ]
)
