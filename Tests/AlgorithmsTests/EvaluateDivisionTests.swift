import Testing
@testable import algorithms

struct EvaluateDivisionTests {
    @Test func evaluatesDirectAndReciprocalQueriesInOrder() {
        let results = EvaluateDivision().calcEquation(
            [["a", "b"]], [2], [["b", "a"], ["a", "b"], ["b", "a"]]
        )

        #expect(results == [0.5, 2, 0.5])
    }

    @Test func combinesForwardAndReverseEdges() throws {
        let results = EvaluateDivision().calcEquation(
            [["a", "b"], ["c", "b"], ["c", "d"]], [2, 3, 5],
            [["a", "d"], ["d", "a"]]
        )

        try #require(results.count == 2)
        #expect(abs(results[0] - 10.0 / 3.0) < 1e-9)
        #expect(abs(results[1] - 0.3) < 1e-9)
    }

    @Test func returnsOneOnlyForKnownSelfQueries() {
        let results = EvaluateDivision().calcEquation(
            [["a", "b"]], [4],
            [["b", "b"], ["x", "x"], ["a", "x"], ["x", "b"]]
        )

        #expect(results == [1, -1, -1, -1])
    }

    @Test func searchesAgainAfterExhaustingADisconnectedCycle() {
        let results = EvaluateDivision().calcEquation(
            [["a", "b"], ["b", "c"], ["a", "c"], ["c", "d"], ["x", "y"]],
            [2, 3, 6, 4, 5],
            [["a", "x"], ["a", "d"]]
        )

        #expect(results == [-1, 24])
    }
}
