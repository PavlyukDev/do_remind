import Foundation

// Synchronous helper allows thread inspection in Swift 6.
// Otherwise it throws https://forums.swift.org/t/thread-ismainthread-throwing-compiler-warnings/79759
nonisolated func logThread(_ message: String) {
  print("\(message): main thread = \(Thread.isMainThread)")
}

nonisolated func doWork() async {
  logThread("nonisolated async")
  blockingWork(1)
}

nonisolated(nonsending) func callerWork() async {
  logThread("nonisolated(nonsending)")
  blockingWork(1)
}

@concurrent
func backgroundWork() async {
  logThread("@concurrent")
  blockingWork(1)
}

func testActorIsolation() async {
  await Task { @MainActor in
    logThread("Started")
    await doWork()
    await callerWork()
    await backgroundWork()
    logThread("Finished")
  }.value
}

actor Network {
  func letsDoIt() {
    logThread("Let's do it from the network")
  }
}

@MainActor
class MyClass {
  let network = Network()
  func testThread() {
    Task {
      logThread("I am on")
      try? await letsWait()
      letsWaitOnMain()
      await network.letsDoIt()
    }
  }

  func letsWait() async throws {
    logThread("I am spleeping on")
    // DOESN'T BLOCK MAIN THREAD!!!
    try await Task.sleep(for: .seconds(1))
    logThread("I woke up spleeping on")
  }


  func letsWaitOnMain() {
    logThread("I am spleeping on")
    // DO BLOCK MAIN THREAD!!!
    Thread.sleep(forTimeInterval: 1)
    logThread("I woke up spleeping on")
  }
}
