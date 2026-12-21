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
        .executable(name: "GlideBench", targets: ["GlideBench"]),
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
        .executableTarget(
            name: "GlideBench",
            dependencies: ["GlideCore"],
            path: "Sources/GlideBench"
        ),
        .testTarget(
            name: "GlideCoreTests",
            dependencies: ["GlideCore"],
            path: "Tests/GlideCoreTests"
        ),
    ]
)
