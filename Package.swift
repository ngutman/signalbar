// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SignalBar",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "SignalBar", targets: ["SignalBar"])
    ],
    targets: [
        .target(name: "SignalBarCore"),
        .executableTarget(name: "SignalBar", dependencies: ["SignalBarCore"]),
        .testTarget(name: "SignalBarCoreTests", dependencies: ["SignalBarCore"]),
        .testTarget(name: "SignalBarTests", dependencies: ["SignalBar"])
    ])
