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
