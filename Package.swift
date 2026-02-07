// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "swift-markdown-ui",
  platforms: [
    .iOS(.v18),
    .macOS(.v15),
  ],
  products: [
    .library(name: "MarkdownUI", targets: ["MarkdownUI"]),
    .executable(name: "mdv", targets: ["MarkdownViewer"]),
  ],
  dependencies: [
    .package(url: "https://github.com/swiftlang/swift-markdown.git", from: "0.7.3"),
    .package(url: "https://github.com/apple/swift-argument-parser", from: "1.0.0"),
  ],
  targets: [

    .target(
      name: "MarkdownUI",
      dependencies: [
        .product(name: "Markdown", package: "swift-markdown")
      ]
    ),

    .testTarget(
      name: "MarkdownUITests",
      dependencies: [
        "MarkdownUI",
        .product(name: "Markdown", package: "swift-markdown"),
      ]
    ),

    .executableTarget(
      name: "MarkdownViewer",
      dependencies: [
        "MarkdownUI",
        .product(name: "ArgumentParser", package: "swift-argument-parser"),
        .product(name: "Markdown", package: "swift-markdown"),
      ]
    ),
  ]
)
