// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "TZBuddy",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "TZBuddy",
            path: "Sources/TZBuddy"
        )
    ]
)
