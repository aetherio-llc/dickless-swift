// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "DicklessSDK",
    platforms: [.macOS(.v12), .iOS(.v15), .tvOS(.v15), .watchOS(.v8)],
    products: [
        .library(name: "DicklessSDK", targets: ["DicklessSDK"]),
    ],
    targets: [
        .target(name: "DicklessSDK"),
    ]
)
