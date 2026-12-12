// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScreenShield",
    platforms: [
        .iOS(.v13),
        .macOS(.v11),
        .tvOS(.v13),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "ScreenShield", targets: ["ScreenShield"]),
    ],
    targets: [
        .target(
            name: "ScreenShield",
            path: "Sources/ScreenShield"
        ),
        .testTarget(
            name: "ScreenShieldTests",
            dependencies: ["ScreenShield"],
            path: "Tests/ScreenShieldTests"
        ),
    ]
)
