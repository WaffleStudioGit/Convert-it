// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ConvertCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "ConvertCore", targets: ["ConvertCore"]),
    ],
    targets: [
        .target(
            name: "ConvertCore",
            path: "Sources/ConvertCore"
        ),
        .testTarget(
            name: "ConvertCoreTests",
            dependencies: ["ConvertCore"],
            path: "Tests/ConvertCoreTests"
        ),
    ]
)
