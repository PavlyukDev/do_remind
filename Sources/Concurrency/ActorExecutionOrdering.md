# Actor Execution Ordering

Must watch video [WWDC21: Swift concurrency: Behind the scenes | Apple](https://www.youtube.com/watch?v=f-re0WpYzZo&t=10s)

The idea of this experiment is to show that creating two tasks in a row does not guarantee that the actor methods will be executed in the same order.

```swift
let first = Task { await pool.update(1) }
let second = Task { await pool.update(2) }

await first.value
await second.value
```

Even though the actor executes isolated synchronous methods one at a time, the tasks are scheduled independently. The result can be either `[1, 2]` or `[2, 1]`.

To reproduce it, run the same code multiple times and check the execution order.

An actor guarantees safe access to its isolated state, but it does not guarantee FIFO execution.

## Global actor

The idea here is to make both tasks execute on the same actor from the beginning, instead of letting them reach the actor independently.

```swift
@globalActor
actor GlobalCooperativePoolActor {
    static let shared = GlobalCooperativePoolActor()
    private init() {}
}

@GlobalCooperativePoolActor
final class OrderingPool {
    private(set) var order: [Int] = []

    func update(_ value: Int) {
        order.append(value)
    }
}
```

The class itself needs to be isolated to the global actor, not just the task closures.

```swift
let pool = OrderingPool()

let first = Task { @GlobalCooperativePoolActor in
    pool.update(1)
}

let second = Task { @GlobalCooperativePoolActor in
    pool.update(2)
}

await first.value
await second.value
```

There is no need to use `await` inside the tasks because both the tasks and the class are isolated to the same global actor.

In Swift 6, the initial jobs of explicitly isolated tasks are enqueued directly on the actor in creation order ([SE-0431](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0431-isolated-any-functions.md)). This removes the initial scheduling race, but the actor's executor does not have to execute jobs in FIFO order.
