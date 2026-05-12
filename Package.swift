// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-basic-auth",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "BasicAuth", targets: ["BasicAuth"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0"),
        .package(url: "https://github.com/bare-swift/swift-base64.git", from: "0.1.0")
    ],
    targets: [
        .target(
            name: "BasicAuth",
            dependencies: [
                .product(name: "Base64", package: "swift-base64")
            ]
        ),
        .testTarget(
            name: "BasicAuthTests",
            dependencies: ["BasicAuth"]
        )
    ]
)
