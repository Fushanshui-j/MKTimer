// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKTimer",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKTimer", targets: ["MKTimer"])],
    dependencies: [],
    targets: [
        .target(name: "MKTimer", dependencies: [], path: "MKTimer/Classes")
    ]
)
