// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WindowSnap",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "WindowSnapCore"),
        .executableTarget(name: "WindowSnap", dependencies: ["WindowSnapCore"]),
        // XCTest and swift-testing need full Xcode; this stays runnable with just Command Line Tools.
        .executableTarget(name: "WindowSnapChecks", dependencies: ["WindowSnapCore"]),
    ]
)
