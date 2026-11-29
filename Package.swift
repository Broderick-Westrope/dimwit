// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "dimwit",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "dimwit",
            path: "Sources/dimwit",
            linkerSettings: [.linkedFramework("Carbon")]
        )
    ]
)
