// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MediMinder",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "MediMinder", targets: ["MediMinder"])
    ],
    dependencies: [
        .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "5.0.0")
    ],
    targets: [
        .target(
            name: "MediMinder",
            dependencies: [
                .product(name: "RevenueCat", package: "purchases-ios")
            ]
        )
    ]
)
