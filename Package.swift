// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ARTiledImageView",
    platforms: [.iOS(.v12)],
    products: [
        .library(name: "ARTiledImageView", targets: ["ARTiledImageView"])
    ],
    dependencies: [
        .package(url: "https://github.com/SDWebImage/SDWebImage.git", from: "5.21.0")
    ],
    targets: [
        .target(
            name: "ARTiledImageView",
            dependencies: [.product(name: "SDWebImage", package: "SDWebImage")]
        )
    ]
)
