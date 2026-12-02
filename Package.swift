// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "ComicBookSourceOPDS",
  platforms: [
    .macOS(.v27),
    .iOS(.v27),
  ],
  products: [
    .library(
      name: "ComicBookSourceOPDS",
      targets: ["ComicBookSourceOPDS"]
    )
  ],
  dependencies: [
    .package(url: "https://github.com/veganstraightedge/ComicBookSource.swift.git", from: "0.1.0"),
    .package(url: "https://github.com/veganstraightedge/OPDS.swift.git", from: "0.1.0"),
  ],
  targets: [
    .target(
      name: "ComicBookSourceOPDS",
      dependencies: [
        .product(name: "ComicBookSource", package: "ComicBookSource.swift"),
        .product(name: "OPDS", package: "OPDS.swift"),
      ]
    ),
    .testTarget(
      name: "ComicBookSourceOPDSTests",
      dependencies: ["ComicBookSourceOPDS"],
      resources: [.copy("Fixtures")]
    ),
  ]
)
