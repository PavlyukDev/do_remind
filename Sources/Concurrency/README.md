
## Concurrency

| Command | Experiment |
| --- | --- |
| `swift run concurrency gcd` | DispatchQueue and DispatchGroup with 100 blocking operations |
| `swift run concurrency async` | TaskGroup with 100 suspending operations |
| `swift run concurrency blocking` | TaskGroup with 100 blocking operations and thread IDs |
| `swift run concurrency isolation` | MainActor, nonisolated async, caller isolation, and @concurrent |
| `swift run concurrency async_sequence`   | An example of confirming `AsyncSequence` and `AsyncIteratorProtocol`  |
| `swift run concurrency cooperative_pool`  | An example of Cooperative pool in swift concurrency, or why task order for an actor is not always the same [more](./ActorExecutionOrdering.md) |
| `swift run concurrency cooperative_pool_global_actor` | An example of Cooperative pool in swift concurrency but with a global actor [more](./ActorExecutionOrdering.md) |
 
Compare the first three experiments in separate runs. GCD can compensate for blocked workers; Swift's cooperative executor normally uses a limited pool. Task.sleep suspends instead of blocking, so the 100 tasks can finish in roughly one second. The observed GCD limit of 64 is not a guaranteed API contract.

Blocking calls are intentional demonstrations, not production patterns.

### Swift 6.2 actor isolation

Run the isolation experiment with the default package settings:

```sh
swift run Concurrency isolation
```

With the previous semantics, doWork switches to the generic executor. Enable caller-actor inheritance to compare:

```sh
swift run -Xswiftc -enable-upcoming-feature -Xswiftc NonisolatedNonsendingByDefault Concurrency isolation
```

Alternatively, uncomment the upcoming feature in Package.swift. With it enabled, doWork inherits MainActor in this experiment. Explicit nonisolated(nonsending) inherits the caller with either setting; @concurrent switches to the generic executor.

## Gotchas
- You can only schedule a Timer on the main thread 🙀
