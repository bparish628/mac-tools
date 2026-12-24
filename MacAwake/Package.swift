// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MacAwake",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "MacAwakeCore"),
        .executableTarget(name: "MacAwake", dependencies: ["MacAwakeCore"]),
        // XCTest and swift-testing need full Xcode; this stays runnable with just Command Line Tools.
        .executableTarget(name: "MacAwakeChecks", dependencies: ["MacAwakeCore"]),
    ]
)
