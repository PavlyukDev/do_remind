# Repository guide

`do_remind` is a Swift and iOS practice repository. The root Swift package requires Swift 6.2 or later and supports macOS 14 and iOS 26. Use `Package.swift` as the source of truth for targets and platform requirements.

## Where to work

- `Sources/Algorithms` contains algorithm exercises. Related tests are in `Tests/AlgorithmsTests`.
- `Sources/DesignTasks` contains design exercises. Related tests are in `Tests/DesignTasksTests`.
- `Sources/Concurrency` contains the `concurrency` executable. Its `README.md` lists the experiments and their arguments. Some experiments intentionally block threads to demonstrate scheduler behavior.
- `Sources/SwiftUI/Views` contains standalone SwiftUI view examples. Use the `SwiftUIExamples` scheme in Xcode and include a `#Preview` when adding a view example.
- `Examples/AlertsApp` contains a separate Xcode project. The app tests live in `Examples/AlertsApp/AlertsAppTests`.

## Verification

- Run `swift test` from the repository root for the Swift package tests. Use `swift test --filter <name>` to run a specific suite or test.
- Run `swift run concurrency async` to try the async experiment. See `Sources/Concurrency/README.md` for other commands.
- For the app tests, open `Examples/AlertsApp/AlertsApp.xcodeproj` in Xcode, select the `AlertsApp` scheme and an iOS simulator running iOS 27.2 or later, and choose **Product > Test**.
- Keep exercise notes and examples in sync when changing the behavior they demonstrate.
