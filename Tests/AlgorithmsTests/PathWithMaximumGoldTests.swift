import Testing
@testable import algorithms

struct PathWithMaximumGoldTests {
    @Test func allZerosReturnZero() {
        #expect(PathwithMaximumGold().getMaximumGold([[0, 0], [0, 0]]) == 0)
    }

    @Test func collectsSingleCell() {
        #expect(PathwithMaximumGold().getMaximumGold([[7]]) == 7)
    }

    @Test func diagonalCellsAreDisconnected() {
        let grid = [[4, 0], [0, 9]]
        #expect(PathwithMaximumGold().getMaximumGold(grid) == 9)
    }

    @Test func choosesRichestSegmentAcrossZeroBarriers() {
        let grid = [[8, 0, 4, 5, 0, 2]]
        #expect(PathwithMaximumGold().getMaximumGold(grid) == 9)
    }

    @Test func cannotRevisitJunctionToCollectEveryBranch() {
        let grid = [
            [0, 6, 0],
            [5, 8, 7],
            [0, 9, 0]
        ]
        #expect(PathwithMaximumGold().getMaximumGold(grid) == 24)
    }

    @Test func followsPathThatRequiresBothHorizontalDirections() {
        let grid = [
            [1, 2, 3],
            [0, 0, 4],
            [7, 6, 5]
        ]
        #expect(PathwithMaximumGold().getMaximumGold(grid) == 28)
    }
}
