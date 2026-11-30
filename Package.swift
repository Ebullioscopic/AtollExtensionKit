// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AtollExtensionKit",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "AtollExtensionKit",
            targets: ["AtollExtensionKit"]
        ),
    ],
    dependencies: [
        // Local checkout used while AtollRPC 2.0 is in development.
        // NOTE: switch to the URL form below before tagging AtollExtensionKit 2.0.0.
        .package(path: "../AtollRPC"),
        // .package(url: "https://github.com/Ebullioscopic/AtollRPC.git", from: "2.0.0"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "AtollExtensionKit",
            dependencies: [
                .product(name: "AtollRPC", package: "AtollRPC"),
            ],
            path: "Sources/AtollExtensionKit"
        ),
        .testTarget(
            name: "AtollExtensionKitTests",
            dependencies: [
                "AtollExtensionKit",
                .product(name: "AtollRPC", package: "AtollRPC"),
            ]
        ),
    ]
)
