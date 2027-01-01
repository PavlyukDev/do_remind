# do_remind

A personal Swift and iOS engineering lab for refreshing existing knowledge,
exploring modern APIs, and recording what the experiments reveal.

## Getting started

The root [Swift package](Package.swift) requires Swift 6.2 or later and supports
macOS 14+ and iOS 26+. Open `Package.swift` in Xcode to browse the package, or run
these commands from the repository root.

```sh
swift test
swift run concurrency async
```

Use `swift test --filter <name>` to run a specific package test or suite. See the
[concurrency experiment guide](Sources/Concurrency/README.md) for all commands.

## Repository structure

| Path | Contents |
| --- | --- |
| [Sources/Algorithms](Sources/Algorithms) | Algorithm exercises and [notes](Sources/Algorithms/README.md) on arrays, trees, graphs, heaps, and dynamic programming |
| [Sources/Concurrency](Sources/Concurrency) | The `concurrency` executable, with experiments on GCD, task groups, actor isolation, async sequences, and the cooperative executor |
| [Sources/DesignTasks](Sources/DesignTasks) | Design exercises including caches, a circuit breaker, token refresh, and a notification client |
| [Sources/SwiftUI/Views](Sources/SwiftUI/Views) | Standalone views and previews in the `SwiftUIExamples` target |
| [Tests/AlgorithmsTests](Tests/AlgorithmsTests) | Swift package tests for the algorithm exercises |
| [Tests/DesignTasksTests](Tests/DesignTasksTests) | Swift package tests for the design exercises |
| [Examples/AlertsApp](Examples/AlertsApp) | A separate Xcode project with app source and simulator tests |

## SwiftUI previews

Open `Package.swift` in Xcode and select the `SwiftUIExamples` scheme. Choose an
iPhone simulator running iOS 26 or later for an iOS preview, or **My Mac** for a
macOS preview. Open a file with a `#Preview`, such as
[AlertView.swift](Sources/SwiftUI/Views/AlertView.swift), choose **Editor > Canvas**,
and click **Resume** if prompted.

Add new view examples under `Sources/SwiftUI` and include a `#Preview` in each
example.

## AlertsApp

Open [AlertsApp.xcodeproj](Examples/AlertsApp/AlertsApp.xcodeproj) in Xcode and
select the `AlertsApp` scheme and an iOS simulator running iOS 27.2 or later. Use
**Product > Run** to launch the app and **Product > Test** to run
[AlertsAppTests](Examples/AlertsApp/AlertsAppTests).
