// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "microsoft-ico",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Microsoft ICO", targets: ["Microsoft ICO"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/microsoft-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Microsoft ICO",
            dependencies: [
                .product(name: "Microsoft", package: "microsoft-publications"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "Microsoft ICO Tests",
            dependencies: [
                .target(name: "Microsoft ICO")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
