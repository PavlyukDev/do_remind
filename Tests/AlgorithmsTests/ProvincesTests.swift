import Testing
@testable import algorithms

@Test
func kokoEatingBananas() {
  let output = KokoEatingBananas().minEatingSpeed([30,11,23,4,20], 5)
  #expect(output == 30)
}

@Test
func threeSum() {
  let output = ThreeSum().threeSum([-1,0,1,2,-1,-4])
  #expect(output == [[-1,-1,2],[-1,0,1]])
}

@Test
func threeSum_1() {
  let output = ThreeSum().threeSum([0,1,1])
  #expect(output == [])
}

@Test
func threeSum_2() {
  let output = ThreeSum().threeSum([0,0,0,0])
  #expect(output == [[0,0,0]])
}

@Test
func threeSum_4() {
  let output = ThreeSum().threeSum([-1,0,1,2,-1,-4])
  #expect(output == [[-1,-1,2],[-1,0,1]])
}

@Test
func threeSum_5() {
  let output = ThreeSum().threeSum([-3, 0, 1, 2, 3])
  #expect(output == [[-3, 0, 3], [-3, 1, 2]])
}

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
