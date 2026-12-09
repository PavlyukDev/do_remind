import Foundation
import Dispatch

func testDispatch() async {
  let queue = DispatchQueue(label: "my_queue", attributes: .concurrent)
  let group = DispatchGroup()
  let date = Date()

  await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
    for i in 0..<100 {
      group.enter()
      queue.async {
        defer { group.leave() }
        print("start queue \(i)")
        sleep(1)
        print("end queue \(i)")
      }
    }
    group.notify(queue: .global()) {
      print("All finished in \(Date().timeIntervalSince(date))")
      continuation.resume()
    }
  }
}
