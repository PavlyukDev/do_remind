//
//  Intervals.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 16.12.26.
//

// 56. Merge Intervals
class MergeIntervals {
  func merge(_ intervals: [[Int]]) -> [[Int]] {
    guard intervals.count > 1 else { return intervals }
    let sortedIntervals = intervals.sorted(by: { $0[0] < $1[0] })
    var currentInterval = sortedIntervals[0]
    var res: [[Int]] = []
    for i in 1..<sortedIntervals.count {
      if currentInterval[1] < sortedIntervals[i][0] {
        res.append(currentInterval)
        currentInterval = sortedIntervals[i]
      } else {
        currentInterval[1] = sortedIntervals[i][1]
      }
    }

    res.append(currentInterval)

    return res
  }
}
