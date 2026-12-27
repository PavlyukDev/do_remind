import Testing
@testable import algorithms

struct HeapTests {
    enum Order: CaseIterable, Sendable {
        case min, max

        func precedes(_ lhs: Int, _ rhs: Int) -> Bool {
            self == .min ? lhs < rhs : lhs > rhs
        }
    }

    @Test(arguments: Order.allCases)
    func emptyHeapCanBeReused(order: Order) {
        var heap = Heap<Int>(sort: order.precedes)
        #expect(heap.isEmpty)
        #expect(heap.count == 0)
        #expect(heap.peek() == nil)
        #expect(heap.pop() == nil)

        for value in [7, -3] {
            heap.insert(value)
            #expect(!heap.isEmpty)
            #expect(heap.peek() == value)
            #expect(heap.peek() == value)
            #expect(heap.count == 1)
            #expect(heap.pop() == value)
            #expect(heap.isEmpty)
            #expect(heap.count == 0)
            #expect(heap.peek() == nil)
            #expect(heap.pop() == nil)
        }
    }

    @Test(arguments: Order.allCases, [
        Array(1...15),
        Array((1...15).reversed()),
        [4, -2, 8, 0, -2, 7, 8, 1, 3, -5],
        [6, 6, 6, 6],
        [0, Int.max, Int.min]
    ])
    func popsInPriorityOrder(order: Order, values: [Int]) {
        var heap = Heap<Int>(sort: order.precedes)
        for (index, value) in values.enumerated() {
            heap.insert(value)
            #expect(heap.count == index + 1)
            #expect(heap.peek() == values.prefix(index + 1).min(by: order.precedes))
        }

        for (index, expected) in values.sorted(by: order.precedes).enumerated() {
            #expect(heap.peek() == expected)
            #expect(heap.pop() == expected)
            #expect(heap.count == values.count - index - 1)
        }
        #expect(heap.isEmpty)
        #expect(heap.pop() == nil)
    }

    @Test(arguments: Order.allCases)
    func insertionAfterPopRestoresPriority(order: Order) {
        var heap = Heap<Int>(sort: order.precedes)
        for value in [5, 1, 9] {
            heap.insert(value)
        }
        #expect(heap.pop() == (order == .min ? 1 : 9))

        heap.insert(0)
        heap.insert(10)
        #expect(heap.count == 4)
        let expected = order == .min ? [0, 5, 9, 10] : [10, 5, 1, 0]
        for value in expected {
            #expect(heap.pop() == value)
        }
        #expect(heap.isEmpty)
    }
}
