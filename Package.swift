// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "do_remind",
  platforms: [.macOS(.v14)],
  products: [
    .executable(
      name: "concurrency",
      targets: [
        "Concurrency"
      ]
    )
  ],
  targets: [
    .executableTarget(
      name: "Concurrency",
      swiftSettings: [
        .swiftLanguageMode(.v6),
        // Uncomment to test Swift 6.2 caller-actor inheritance:
        // .enableUpcomingFeature("NonisolatedNonsendingByDefault")
      ]
    )
  ]
)
