// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FocusTime",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "FocusTime",
            path: "Sources/FocusTime"
        )
    ]
)
