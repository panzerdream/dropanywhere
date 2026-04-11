// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "DropAnywhere",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "DropAnywhere",
            targets: ["DropAnywhere"]
        ),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "DropAnywhere",
            dependencies: [],
            path: ".",
            exclude: ["Package.swift"],
            resources: []
        )
    ]
)