//
//  StackPointersBinarySearch.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 14.12.26.
//

//15. 3Sum

class ThreeSum {
  func threeSum(_ nums: [Int]) -> [[Int]] {
    let nums = nums.sorted()
    var res: [[Int]] = []

    for i in 0..<nums.count - 2 {
      if i > 0 && nums[i] == nums[i-1] {
        continue
      }
      var left = i + 1
      var right = nums.count - 1

      while left < right {
        let sum = nums[i] + nums[left] + nums[right]
        if sum == 0 {
          res.append([nums[i], nums[left], nums[right]])
          right -= 1
          left += 1

          while left < right && nums[left] == nums[left - 1] {
            left += 1
          }

          while left < right && nums[right] == nums[right + 1] {
            right -= 1
          }
          continue
        }
        if sum > 0 {
          right -= 1
        } else {
          left += 1
        }
      }
    }

    return Array(res)
  }
}
