import Testing
@testable import algorithms

@Test func recursionCountsConnectedAndIsolatedCities_0() {
  let connections = [
    [1],
  ]

  #expect(SolutionRecursion().findCircleNum(connections) == 1)
}

@Test func recursionCountsConnectedAndIsolatedCities_1() {
  let connections = [
    [1, 1, 0],
    [1, 1, 0],
    [0, 0, 1],
  ]

  #expect(SolutionRecursion().findCircleNum(connections) == 2)
}

@Test func recursionCountsConnectedAndIsolatedCities_2() {
  let connections = [
    [1, 0, 0, 0],
    [0, 1, 0, 0],
    [0, 0, 1, 1],
    [0, 0, 1, 1]
  ]

  #expect(SolutionRecursion().findCircleNum(connections) == 3)
}

@Test func countsConnectedAndIsolatedCities_0() {
  let connections = [
    [1],
  ]

  #expect(Solution().findCircleNum(connections) == 1)
}

@Test func countsConnectedAndIsolatedCities_1() {
  let connections = [
    [1, 1, 0],
    [1, 1, 0],
    [0, 0, 1],
  ]

  #expect(Solution().findCircleNum(connections) == 2)
}

@Test func countsConnectedAndIsolatedCities_2() {
  let connections = [
    [1, 0, 0, 0],
    [0, 1, 0, 0],
    [0, 0, 1, 1],
    [0, 0, 1, 1]
  ]

  #expect(Solution().findCircleNum(connections) == 3)
}
