// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Glide",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "GlideCore", targets: ["GlideCore"]),
        .executable(name: "Glide", targets: ["Glide"]),
    ],
    targets: [
        .target(
            name: "GlideCore",
            path: "Sources/GlideCore"
        ),
        .executableTarget(
            name: "Glide",
            dependencies: ["GlideCore"],
            path: "Sources/Glide"
        ),
        .testTarget(
            name: "GlideCoreTests",
            dependencies: ["GlideCore"],
            path: "Tests/GlideCoreTests"
        ),
    ]
)
