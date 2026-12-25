// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NeumorphicSwiftUI",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "NeumorphicSwiftUI", targets: ["NeumorphicSwiftUI"]),
    ],
    targets: [
        .target(name: "NeumorphicSwiftUI"),
        // The example app, compiled but not shipped, so CI keeps it building against the API.
        .target(
            name: "NeumorphicDemo",
            dependencies: ["NeumorphicSwiftUI"],
            path: "Examples/DemoApp",
            exclude: ["README.md"]
        ),
        .testTarget(name: "NeumorphicSwiftUITests", dependencies: ["NeumorphicSwiftUI", "NeumorphicDemo"]),
    ]
)
