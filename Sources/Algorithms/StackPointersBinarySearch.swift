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

// 875: Koko Eating Bananas
class KokoEatingBananas {
  func minEatingSpeed(_ piles: [Int], _ h: Int) -> Int {
    var left = 1
    var right = piles.max()!
    var res = right

    while left <= right {
      let mid = left + (right - left) / 2

      let hours = piles.reduce(Int(0)) { res, p in
        return res + (p + mid - 1) / mid
      }
      if hours > h {
        left = mid + 1
      } else {
        right = mid - 1
      }
      if hours <= h {
        res = mid
      }

    }

    return res
  }
}
