# DFS (Depth-First Search)

## Number of Provinces

[LeetCode 547](https://leetcode.com/problems/number-of-provinces/)

I started with this problem because I read it the day before and couldn't stop thinking about it.

My first mistake was treating the matrix as a map. I wanted to move to the next row or column, which would actually make sense for Number of Islands.

But here the matrix represents connections: `isConnected[i][j] == 1` means city i is directly connected to city j. There are n cities, not n * n.

The idea is quite simple once you understand that:

- Iterate over the cities.
- If a city hasn't been visited, we've found a new province.
- Visit all the cities connected to it, directly or indirectly.
- Once we finish the traversal, move on to the next unvisited city.

Initially, I used a two-dimensional cache. No need for that: we only care whether a city has been visited, not whether a particular connection has been checked. A `[Bool]` of size n is enough.

## Recursive DFS

The recursion handles the stack for us. Mark the city as visited before going deeper, otherwise we can end up in a cycle.

```swift
func findCircleNum(_ isConnected: [[Int]]) -> Int {
    var visited = Array(repeating: false, count: isConnected.count)
    var provinceCount = 0

    func dfs(_ city: Int) {
        visited[city] = true

        for (neighbor, connection) in isConnected[city].enumerated()
        where connection == 1 && !visited[neighbor] {
            dfs(neighbor)
        }
    }

    for city in isConnected.indices where !visited[city] {
        provinceCount += 1
        dfs(city)
    }

    return provinceCount
}
```

## Iterative DFS

I got stuck trying to replace recursion with a while loop. The missing piece was that I needed to manage the stack myself. In Swift, a regular array works perfectly fine.

```swift
func findCircleNumDFS(_ isConnected: [[Int]]) -> Int {
    var visited = Array(repeating: false, count: isConnected.count)
    var provinceCount = 0

    for city in isConnected.indices where !visited[city] {
        provinceCount += 1
        visited[city] = true
        var stack = [city]

        while let current = stack.popLast() {
            for (neighbor, connection) in isConnected[current].enumerated()
            where connection == 1 && !visited[neighbor] {
                visited[neighbor] = true
                stack.append(neighbor)
            }
        }
    }

    return provinceCount
}
```

An important detail: mark the city as visited when adding it to the stack, not when popping it. Otherwise, the same city can end up in the stack multiple times.

## Quick cheat sheet

- DFS goes deeper along a branch before processing other pending branches. It doesn't necessarily find the farthest node.
- Use recursion or an explicit stack (LIFO — last in, first out).
- In Swift, `append()` is amortized O(1), and `popLast()` is O(1) for a uniquely owned array.
- Use it for connected components, tree traversal, reachability, and backtracking.
- Recursive DFS can cause a stack overflow even if there is enough RAM.

| Representation | Time | Auxiliary space |
| --- | --- | --- |
| Adjacency matrix | O(n²) | O(n) |
| Adjacency list | O(V + E) | O(V) |
| Grid (rows × columns) | O(rows × columns) | O(rows × columns) |

These are worst-case bounds for visiting the entire graph, assuming each vertex or cell is processed once. V is the number of vertices, E is the number of edges.

One thing I got wrong in the complexity calculation: space is about how much extra memory we hold at the same time. The visited array takes O(n), and the recursion stack can be at most O(n) deep. We add them, not multiply: O(n) + O(n) = O(n). The input matrix isn't included in auxiliary space.

Test: single node, isolated nodes, all connected, indirect connections, and cycles.

Next: [BFS](bfs.md).
