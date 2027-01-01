//
//  PathWithMaxGold.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 24.12.26.
//
// 1219. Path with Maximum Gold
class PathwithMaximumGold {
  func getMaximumGold(_ grid: [[Int]]) -> Int {
    let rows = grid.count
    let cols = grid[0].count
    var visited: [[Bool]] = .init(
      repeating: .init(
        repeating: false,
        count: cols
      ),
      count: rows
    )

    func search(_ row: Int, _ col: Int) -> Int {
      guard row >= 0, row < rows,
            col >= 0, col < cols else { return 0 }
      guard !visited[row][col] else { return 0 }
      guard grid[row][col] != 0 else { return 0 }

      defer { visited[row][col] = false }
      visited[row][col] = true

      return max(
        search(row + 1, col),
        search(row, col - 1),
        search(row - 1, col),
        search(row, col + 1),
      ) + grid[row][col]
    }

    var res = 0

    for i in 0..<rows {
      for j in 0..<cols {
        res = max(res, search(i,j))
      }
    }
    return res
  }
}
