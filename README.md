# do_remind

A personal iOS engineering lab: rediscovering Swift and iOS, one experiment at a time.

The goal is to refresh existing knowledge, explore modern APIs, validate assumptions through practical experiments, and record discoveries for future reference.

## Getting started

Requires macOS 14+ and Swift 6.2 or later. Open [Package.swift](Package.swift) in Xcode to browse the package, or run these commands from the repository root.

```sh
swift run concurrency async
swift test
```

## Practice areas

| Area | What to explore |
| --- | --- |
| [Algorithms](Sources/Algorithms/README.md) | Arrays, trees, graph traversal, and dynamic programming |
| [Concurrency](Sources/Concurrency/README.md) | GCD, task groups, actor isolation, async sequences, and the cooperative executor |
| [Design tasks](Sources/DesignTasks) | LRU cache, circuit breaker, token refresh, currency conversion, and tic-tac-toe |
| [SwiftUI](#swiftui-practice) | Interactive Xcode previews for standalone views |

## SwiftUI practice

Open `Package.swift` in Xcode and select the `SwiftUIExamples` scheme. Choose an
**iPhone simulator** running iOS 26 or later for an iOS preview, or **My Mac** for
a macOS preview. Open [](Sources/SwiftUI/AlertView.swift)a file with a #Preview, choose
**Editor > Canvas**, and click **Resume** if prompted.

Add new examples in `Sources/SwiftUI`, with a `#Preview` in each view file.

## Structure

```text
do_remind/
├── .gitignore
├── LICENSE
├── Package.swift
├── README.md
├── Sources/
│   ├── Algorithms/
│   │   ├── 3sum.md
│   │   ├── ArraysAndHashMap.swift
│   │   ├── BinaryTreesAndRecursion.swift
│   │   ├── DecodeString.swift
│   │   ├── DynamicProgramming.swift
│   │   ├── InstantRunoffVoting.swift
│   │   ├── Intervals.swift
│   │   ├── Matrix.swift
│   │   ├── Provinces.swift
│   │   ├── README.md
│   │   ├── StackPointersBinarySearch.swift
│   │   ├── bfs.md
│   │   ├── coin-change.md
│   │   └── dfs.md
│   ├── Concurrency/
│   │   ├── ActorExecutionOrdering.md
│   │   ├── ActorIsolation.swift
│   │   ├── AsyncWriter.swift
│   │   ├── CooperativePool.swift
│   │   ├── GCD.swift
│   │   ├── README.md
│   │   ├── TaskGroups.swift
│   │   ├── Tasks.swift
│   │   ├── Utills.swift
│   │   └── main.swift
│   ├── DesignTasks/
│   │   ├── CircuitBreaker.swift
│   │   ├── CurrencyConverter.swift
│   │   ├── LRUCache.swift
│   │   ├── TicTacToe.swift
│   │   └── TokenManager.swift
│   └── SwiftUI/
│       └── AlertView.swift
└── Tests/
    ├── AlgorithmsTests/
    │   ├── CoinChangeTests.swift
    │   ├── DecodeStringTests.swift
    │   ├── InstantRunoffVotingTests.swift
    │   ├── ProvincesTests.swift
    │   └── StackPointersBinarySearchTests.swift
    └── DesignTasksTests/
        ├── CircuitBreakerTests.swift
        ├── CurrencyConverterTests.swift
        ├── LRUCacheTests.swift
        ├── TicTacToeTests.swift
        └── TokenManagerTests.swift
```

