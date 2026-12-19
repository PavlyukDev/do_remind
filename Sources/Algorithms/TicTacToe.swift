//
//  TicTacToe.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 19.12.26.
//

//## 348. Design Tic-Tac-Toe — Medium
//
//Design a Tic-Tac-Toe game for two players on an `n × n` board.
//
//Initially, all cells are empty. Players take turns placing their marks on the board. A player wins when they occupy every cell in any row, column, main diagonal, or anti-diagonal.
//
//
//### Requirements
//
//- `init(n)` initializes an empty `n × n` board.
//- `move(row, col, player)` places the player's mark at the specified position.
//- After each move, return:
//  - `0` if nobody has won.
//  - `1` if player 1 has won.
//  - `2` if player 2 has won.
//
//### Example
//
//```swift
//let game = TicTacToe(3)
//
//game.move(0, 0, 1) // 0
//game.move(0, 2, 2) // 0
//game.move(1, 1, 1) // 0
//game.move(2, 0, 2) // 0
//game.move(2, 2, 1) // 1
//```
//
//The board evolves as follows:
//
//```text
//X . .     X . O     X . O     X . O     X . O
//. . .  →  . . .  →  . X .  →  . X .  →  . X .
//. . .     . . .     . . .     O . .     O . X
//```
//
//Player 1 wins along the main diagonal.
//
//### Constraints
//
//- `2 <= n <= 100`
//- `0 <= row, col < n`
//- `player` is either `1` or `2`.
//- Every move is guaranteed to target an empty cell.
//- No further moves are made after a player wins.
//- At most `n²` calls to `move` are made.
//
//**Follow-up:** Implement `move()` with O(1) time complexity. Can you also achieve O(n) space complexity?

class Player {
  var row: [Int] = []
  var col: [Int] = []
  var diagonal: Int = 0
  var antiDiagonal: Int = 0

  init(_ n: Int) {
    row = .init(repeating: 0, count: n)
    col = .init(repeating: 0, count: n)
  }
}

class TicTacToe {
  private let playerOne: Player
  private let playerTwo: Player
  private let n: Int

  init(_ n: Int) {
    self.n = n
    playerOne = Player(n)
    playerTwo = Player(n)
  }

  func move(_ row: Int, _ col: Int, _ player: Int) -> Int {
    let currentPlayer = player == 1 ? playerOne : playerTwo

    currentPlayer.row[row] += 1
    currentPlayer.col[col] += 1
    if row == col {
      currentPlayer.diagonal += 1
    }
    if row + col == n - 1 {
      currentPlayer.antiDiagonal += 1
    }

    let state = currentPlayer.row[row] == n
    || currentPlayer.col[col] == n
    || currentPlayer.diagonal == n
    || currentPlayer.antiDiagonal == n

    return state ? player : 0
  }
}

//Extend your implementation to support a configurable winning line length

//A player wins when they have at least winCount consecutive marks horizontally, vertically, or diagonally, anywhere on the board.
//
//For example, with n = 5 and winCount = 3:
//O O . . .
//. . . . .
//. X X X .
//. . . . .
//. . . . .
//
//Player 1 wins, even though the entire row is not occupied.
//
//Additional constraint: 1 <= winCount <= n.
//

class TicTacToeCustomWinCount {
  private var board: [[Int]]
  private let winCount: Int
  init(_ n: Int, _ winCount: Int) {
    self.winCount = winCount
    board = .init(
      repeating:
          .init(
            repeating: 0,
            count: n
          ),
      count: n
    )
  }

  func countConsecutive(_ row: Int, _ col: Int, rowOffset: Int, colOffset: Int, player: Int) -> Int {
    var currentRow = row + rowOffset
    var currentColumn = col + colOffset
    var count = 0

    while currentRow >= 0 && currentRow < board.count
            && currentColumn >= 0 && currentColumn < board.count
            && board[currentRow][currentColumn] == player {

      count += 1
      currentRow += rowOffset
      currentColumn += colOffset
    }

    return count
  }


  func move(_ row: Int, _ col: Int, _ player: Int) -> Int {
    board[row][col] = player
    let leftRow = countConsecutive(row, col, rowOffset: 0, colOffset: 1, player: player)
    let rightRow = countConsecutive(row, col, rowOffset: 0, colOffset: -1, player: player)
    let rowTotal = leftRow + rightRow + 1

    if rowTotal >= winCount { return player }

    let leftCol = countConsecutive(row, col, rowOffset: 1, colOffset: 0, player: player)
    let rightCol = countConsecutive(row, col, rowOffset: -1, colOffset: 0, player: player)
    let colTotal = leftCol + rightCol + 1

    if colTotal >= winCount { return player }

    let topDiagonal = countConsecutive(row, col, rowOffset: 1, colOffset: 1, player: player)
    let bottomDiagonal = countConsecutive(row, col, rowOffset: -1, colOffset: -1, player: player)
    let diagonal = topDiagonal + bottomDiagonal + 1

    if diagonal >= winCount { return player }

    let topAntiDiagonal = countConsecutive(row, col, rowOffset: 1, colOffset: -1, player: player)
    let bottomAntiDiagonal = countConsecutive(row, col, rowOffset: -1, colOffset: 1, player: player)
    let antiDiagonal = topAntiDiagonal + bottomAntiDiagonal + 1

    if antiDiagonal >= winCount { return player }

    return 0

  }
}
