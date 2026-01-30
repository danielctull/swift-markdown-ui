// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "swift-markdown-ui",
  products: [
    .library(name: "MarkdownUI", targets: ["MarkdownUI"]),
  ],
  targets: [

    .target(
      name: "MarkdownUI"
    ),
  ]
)
