// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacSnap",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "MacSnap",
            targets: ["MacSnap"]
        )
    ],
    targets: [
        .executableTarget(
            name: "MacSnap",
            path: "MacSnap"
        ),
        .testTarget(
            name: "MacSnapTests",
            dependencies: ["MacSnap"],
            path: "MacSnapTests"
        )
    ]
)
