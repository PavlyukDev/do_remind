import Testing
@testable import algorithms

struct CoinChangeTests {
    @Test func zeroNeedsNoCoins() {
        #expect(CoinChange().coinChange([2, 5], 0) == 0)
    }

    @Test func exactMatchNeedsOneCoin() {
        #expect(CoinChange().coinChange([1, 3, 4], 4) == 1)
    }

    @Test func largestCoinFirstCanMissTheMinimum() {
        #expect(CoinChange().coinChange([1, 3, 4], 6) == 2)
    }

    @Test func unreachableRemainderCannotBeUsed() {
        #expect(CoinChange().coinChange([2], 3) == -1)
    }

    @Test func skipsCoinsLargerThanTheTarget() {
        #expect(CoinChange().coinChange([5, 7], 3) == -1)
    }

    @Test func canReuseCoinsDespiteUnreachableSmallerAmounts() {
        #expect(CoinChange().coinChange([5, 2], 9) == 3)
    }
}
