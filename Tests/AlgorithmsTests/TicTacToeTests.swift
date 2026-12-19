//
//  TicTacToeTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 19.12.26.
//

import Testing
@testable import algorithms

@Test
func ticTacToeRowWinning() {
    let game = TicTacToe(3)

    #expect(game.move(2, 0, 1) == 0)
    #expect(game.move(0, 0, 2) == 0)
    #expect(game.move(2, 2, 1) == 0)
    #expect(game.move(1, 1, 2) == 0)
    #expect(game.move(2, 1, 1) == 1)
}

@Test
func ticTacToeColWinning() {
    let game = TicTacToe(3)

    #expect(game.move(0, 0, 1) == 0)
    #expect(game.move(0, 2, 2) == 0)
    #expect(game.move(1, 1, 1) == 0)
    #expect(game.move(2, 2, 2) == 0)
    #expect(game.move(2, 0, 1) == 0)
    #expect(game.move(1, 2, 2) == 2)
}

@Test
func ticTacToeDiagonalWinning() {
    let game = TicTacToe(3)

    #expect(game.move(0, 0, 1) == 0)
    #expect(game.move(0, 2, 2) == 0)
    #expect(game.move(1, 1, 1) == 0)
    #expect(game.move(2, 0, 2) == 0)
    #expect(game.move(2, 2, 1) == 1)
}

@Test
func ticTacToeAntidiagonal() {
    let game = TicTacToe(3)

    #expect(game.move(0, 0, 1) == 0)
    #expect(game.move(0, 2, 2) == 0)
    #expect(game.move(2, 2, 1) == 0)
    #expect(game.move(2, 0, 2) == 0)
    #expect(game.move(0, 1, 1) == 0)
    #expect(game.move(1, 1, 2) == 2)
}

@Test
func ticTacToeDraw() {
    let game = TicTacToe(3)

    #expect(game.move(0, 0, 1) == 0)
    #expect(game.move(0, 1, 2) == 0)
    #expect(game.move(0, 2, 1) == 0)
    #expect(game.move(1, 1, 2) == 0)
    #expect(game.move(1, 0, 1) == 0)
    #expect(game.move(1, 2, 2) == 0)
    #expect(game.move(2, 1, 1) == 0)
    #expect(game.move(2, 0, 2) == 0)
    #expect(game.move(2, 2, 1) == 0)
}

@Test
func ticTacToeRowRequiresEntireBoardWidth() {
    let game = TicTacToe(4)

    for col in 0..<3 {
        #expect(game.move(0, col, 1) == 0)
        #expect(game.move(1, col, 2) == 0)
    }
    #expect(game.move(0, 3, 1) == 1)
}
