import Testing
@testable import algorithms

struct RandomizedSetTests {
    @Test func duplicateInsertionLeavesOnlyOneCopy() {
        let set = RandomizedSet()
        #expect(set.insert(7))
        #expect(!set.insert(7))
        #expect(set.remove(7))
        #expect(!set.remove(7))
        #expect(set.insert(9))
        #expect(set.getRandom() == 9)
    }

    @Test func removingMissingValueLeavesSetUnchanged() {
        let set = RandomizedSet()
        #expect(!set.remove(0))
        #expect(set.insert(-1))
        #expect(!set.remove(0))
        #expect(set.getRandom() == -1)
    }

    @Test func removingMiddleValueUpdatesMovedValuesIndex() {
        let set = RandomizedSet()
        #expect(set.insert(10))
        #expect(set.insert(20))
        #expect(set.insert(30))
        #expect(set.remove(20))
        #expect(set.remove(30))
        #expect(set.getRandom() == 10)
    }

    @Test func lastValueCanBeRemovedAndReinserted() {
        let set = RandomizedSet()
        #expect(set.insert(1))
        #expect(set.insert(0))
        #expect(set.remove(0))
        #expect(set.getRandom() == 1)
        #expect(set.insert(0))
        #expect(set.remove(1))
        #expect(set.getRandom() == 0)
    }

    @Test func randomValuesBelongToCurrentSet() {
        let set = RandomizedSet()
        #expect(set.insert(-5))
        #expect(set.insert(0))
        #expect(set.insert(8))
        #expect(set.remove(-5))

        for _ in 0..<50 {
            #expect([0, 8].contains(set.getRandom()))
        }
    }
}
