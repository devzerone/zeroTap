// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ZeroTap",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "ZeroTap",
            targets: ["ZeroTap"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "ZeroTap",
            path: "Sources/ZeroTap"
        ),
        .testTarget(
            name: "ZeroTapTests",
            dependencies: ["ZeroTap"],
            path: "Tests/ZeroTapTests"
        )
    ]
)
