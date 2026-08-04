// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "WarmMyLap",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "WarmMyLap",
            path: "Sources/WarmMyLap"
        )
    ]
)
