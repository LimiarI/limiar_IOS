// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "LimiarCore",
    products: [.library(name: "LimiarCore", targets: ["LimiarCore"])],
    targets: [
        .target(name: "LimiarCore"),
        .testTarget(name: "LimiarCoreTests", dependencies: ["LimiarCore"]),
    ]
)
