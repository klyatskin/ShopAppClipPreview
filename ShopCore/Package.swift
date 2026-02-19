// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ShopCore",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .library(
            name: "ShopCore",
            targets: ["ShopCore"]
        )
    ],
    targets: [
        .target(
            name: "ShopCore"
        )
    ]
)
