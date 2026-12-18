//
//  Matrix.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 18.12.26.
//

// 48. Rotate Image
class RotateImage {
  func rotate(_ matrix: inout [[Int]]) {
    let n = matrix.count

    for i in 0..<n {
      for j in (i + 1)..<n {
        let current = matrix[i][j]
        matrix[i][j] = matrix[j][i]
        matrix[j][i] = current
      }
    }

    for i in 0..<n {
      matrix[i].reverse()
    }
  }
}

//matrix = [[1,2,3],[4,5,6],[7,8,9]]
//Output [[7,4,1],[8,5,2],[9,6,3]]
