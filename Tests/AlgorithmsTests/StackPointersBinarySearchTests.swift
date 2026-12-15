//
//  StackPointersBinarySearchTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 15.12.26.
//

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

@Test
func searchInRotatedArray_0() {
  let output = SearchRotatedSortedArray().search([1,3], 3)
  #expect(output == 1)
}

@Test
func searchInRotatedArray_1() {
  let output = SearchRotatedSortedArray().search([4,5,6,7,0,1,2], 0)
  #expect(output == 4)
}

@Test
func searchInRotatedArray_2() {
  let output = SearchRotatedSortedArray().search([4,5,6,7,0,1,2], 3)
  #expect(output == -1)
}

@Test
func searchInRotatedArray_3() {
  let output = SearchRotatedSortedArray().search([1], 3)
  #expect(output == -1)
}

@Test
func searchInRotatedArray_4() {
  let output = SearchRotatedSortedArray().search([3,5,1], 3)
  #expect(output == 0)
}

@Test
func searchInRotatedArray_5() {
  let output = SearchRotatedSortedArray().search([4,5,6,7,8,1,2,3], 8)
  #expect(output == 4)
}


