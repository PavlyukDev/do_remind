class SolutionRecursion {
  var cache = [Bool]()

  func findCircleNum(_ isConnected: [[Int]]) -> Int {
    guard !isConnected.isEmpty else { return 0 }

    var res = 0

    cache = .init(
      repeating: false,
      count: isConnected.count
    )

    for i in 0..<isConnected.count where !cache[i]{
      res += 1
      findConnectionNum(i, isConnected)
    }

    return res
  }

  func findConnectionNum(_ cityIndex: Int, _ isConnected: [[Int]]) {
    guard !cache[cityIndex] else { return }

    cache[cityIndex] = true
    for i in isConnected.indices {
      if !cache[i] && isConnected[cityIndex][i] == 1 {
        findConnectionNum(i, isConnected)
      }
    }
  }
}


class Solution {
  func findCircleNum(_ isConnected: [[Int]]) -> Int {
    guard !isConnected.isEmpty else { return 0 }
    var cache = Array(repeating: false, count: isConnected.count)
    var res = 0

    for city in isConnected.indices where !cache[city] {
      res += 1
      cache[city] = true
      var stack = [city]

      while let current = stack.popLast() {
        for (neighbor, connection) in isConnected[current].enumerated()
              where connection == 1 && !cache[neighbor] {
          cache[neighbor] = true
          stack.append(neighbor)
        }
      }
    }

    return res
  }

  func findCircleNumBFS(_ isConnected: [[Int]]) -> Int {
    guard !isConnected.isEmpty else { return 0 }
    var cache = Array(repeating: false, count: isConnected.count)
    var res = 0

    for city in isConnected.indices where !cache[city] {
      res += 1
      cache[city] = true
      var queue = [city]
      var currentIndex = 0

      while currentIndex < queue.count {
        let current = queue[currentIndex]
        for (neighbor, connection) in isConnected[current].enumerated()
              where connection == 1 && !cache[neighbor] {
          cache[neighbor] = true
          queue.append(neighbor)
        }
        currentIndex += 1
      }
    }

    return res
  }
}
