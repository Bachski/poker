// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DogSitterApp",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "DogSitterApp",
            targets: ["DogSitterApp"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "DogSitterApp",
            dependencies: [])
    ]
)
