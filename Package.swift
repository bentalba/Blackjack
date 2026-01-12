// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "BlackjackEngine",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(
            name: "BlackjackEngine",
            targets: ["BlackjackEngine"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "BlackjackEngine",
            dependencies: [],
            path: "BlackjackEngine",
            exclude: ["WatchApp"],
            resources: [
                .process("Assets.xcassets")
            ]
        ),
        .testTarget(
            name: "BlackjackEngineTests",
            dependencies: ["BlackjackEngine"],
            path: "Tests"
        )
    ]
)
