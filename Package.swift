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
    ),
    .library(
      name: "algorithms",
      targets: ["algorithms"]
    ),
    .library(
      name: "design",
      targets: ["design"]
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
    ),
    .target(
      name: "algorithms",
      path: "Sources/Algorithms",
      swiftSettings: [
          .enableUpcomingFeature("StrictConcurrency")
        ]
    ),
    .target(
      name: "design",
      path: "Sources/DesignTasks",
      swiftSettings: [
        .swiftLanguageMode(.v6),
      ]
    ),
    .testTarget(name: "AlgorithmsTests", dependencies: ["algorithms"]),
    .testTarget(name: "DesignTasksTests", dependencies: ["design"])
  ]
)
