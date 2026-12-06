// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "nimbusproxy",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "NimbusProxyCore", targets: ["NimbusProxyCore"]),
        .executable(name: "nimbusproxy", targets: ["nimbusproxy"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", exact: "1.8.2")
    ],
    targets: [
        .target(name: "NimbusProxyCore"),
        .executableTarget(
            name: "nimbusproxy",
            dependencies: [
                "NimbusProxyCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        ),
        .testTarget(
            name: "NimbusProxyCoreTests",
            dependencies: ["NimbusProxyCore"]
        )
    ]
)
