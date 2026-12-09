import Foundation

func testAsync() async {
  let date = Date()
  await withTaskGroup(of: Void.self) { group in
    for i in 0..<100 {
      group.addTask {
        print("start task \(i)")
        try? await Task.sleep(for: .seconds(1))
        print("end task \(i)")
      }
    }
  }
  print("All finished in \(Date().timeIntervalSince(date))")
}

func testAsyncBlocking() async {
  let date = Date()
  await withTaskGroup(of: Void.self) { group in
    for i in 0..<100 {
      group.addTask {
        let threadID = pthread_mach_thread_np(pthread_self())
        print("start task \(i), thread: \(threadID)")
        blockingWork(1)
        print("end task \(i), thread: \(threadID)")
      }
    }
  }
  print("All finished in \(Date().timeIntervalSince(date))")
}
