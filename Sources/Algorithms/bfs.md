# BFS (Breadth-First Search)

## Number of Provinces, again

[LeetCode 547](https://leetcode.com/problems/number-of-provinces/)

After solving the problem with recursive and iterative DFS, I tried BFS. I realized that the condition for finding connected cities is exactly the same. The only difference is the order in which we process them.

DFS uses a stack (LIFO), BFS uses a queue (FIFO — first in, first out).

In Swift, the obvious thing would be to replace `popLast()` with `removeFirst()`. But removing the first element of an Array is O(n), since the remaining elements need to be shifted.

Instead, I can keep the array as it is and use an index pointing to the next element to process. Quite simple.

```swift
func findCircleNumBFS(_ isConnected: [[Int]]) -> Int {
    var visited = Array(repeating: false, count: isConnected.count)
    var provinceCount = 0

    for city in isConnected.indices where !visited[city] {
        provinceCount += 1
        visited[city] = true
        var queue = [city]
        var currentIndex = 0

        while currentIndex < queue.count {
            let current = queue[currentIndex]

            for (neighbor, connection) in isConnected[current].enumerated()
            where connection == 1 && !visited[neighbor] {
                visited[neighbor] = true
                queue.append(neighbor)
            }

            currentIndex += 1
        }
    }

    return provinceCount
}
```

As with DFS, mark cities as visited when adding them to the queue, not when processing them. This way every city is added only once.

The downside of using an index is that the array still holds the cities we've already processed. For this problem that's fine: there are at most n cities, so auxiliary space is still O(n).

## Quick cheat sheet

- BFS visits nodes level by level (in increasing shortest-path distance from the starting node).
- Use a queue (FIFO).
- In Swift, use an array with a moving index or a proper deque. Avoid repeatedly calling `Array.removeFirst()`.
- Use it for shortest paths in unweighted graphs, tree level-order traversal, and connected components.
- It doesn't need recursion.

| Representation | Time | Auxiliary space |
| --- | --- | --- |
| Adjacency matrix | O(n²) | O(n) |
| Adjacency list | O(V + E) | O(V) |
| Grid (rows × columns) | O(rows × columns) | O(rows × columns) |

Worst-case bounds for visiting the entire graph, where V is the number of vertices and E is the number of edges.

## DFS vs BFS

For a graph like this, assuming we add neighbors in increasing order:

```text
       0
      / \
     1   2
    /   / \
   3   4   5
```

- Iterative DFS: 0 → 2 → 5 → 4 → 1 → 3
- BFS: 0 → 1 → 2 → 3 → 4 → 5

Both visit all nodes. For Number of Provinces it doesn't matter which one we use, as long as we visit every connected city.

If I need a shortest path in an unweighted graph, BFS is usually the way to go. If I need to explore branches or backtrack, DFS is a natural choice.

Previous: [DFS](dfs.md).
