//
//  EvaluateDivision.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

// 399. Evaluate Division

class EvaluateDivision {
  func calcEquation(_ equations: [[String]], _ values: [Double], _ queries: [[String]]) -> [Double] {
    var graph: [String: [String: Double]] = [:]
    var visited: Set<String> = []

    for i in 0..<equations.count {
      let dividend = equations[i][0]
      let divisor = equations[i][1]
      let quotient = values[i]
      graph[dividend, default: [:]][divisor] = quotient
      graph[divisor, default: [:]][dividend] = 1/quotient
    }

    func search(_ dividend: String, _ divisor: String) -> Double? {
      guard !visited.contains(dividend) else { return nil }
      guard let nodes = graph[dividend] else { return nil }
      visited.insert(dividend)

      if let multiplier = nodes[divisor] {
        return multiplier
      }

      for (key, multiplier) in nodes where !visited.contains(key) {
        if let res = search(key, divisor)  {
          return res * multiplier
        }
      }

      return nil
    }

    var res: [Double] = []
    for query in queries {
      guard graph[query[0]] != nil && graph[query[1]] != nil else {
        res.append(-1)
        continue
      }
      if query[0] == query[1] {
        res.append(1)
        continue
      }
      res.append(
        search(query[0], query[1]) ?? -1
      )
      visited = []
    }
    return res
  }
}

/*
{
    a: {
        b : 2
    },
    b: {
        a : 0.5,
        c : 3
    },
    c: {
        b: 0.33
    },
    x: {
        y: 4
    },
    y: {
        x: 0.25
    }
}
*/
