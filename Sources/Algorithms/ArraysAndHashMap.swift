// Arrays, hash tables and sliding window

// 209. Minimum Size Subarray Sum
// Sliding window approach

/*
 Given an array of positive integers nums and a positive integer target, return the minimal length of a subarray whose sum is greater than or equal to target. If there is no such subarray, return 0 instead.



 Example 1:

 Input: target = 7, nums = [2,3,1,2,4,3]
 Output: 2
 Explanation: The subarray [4,3] has the minimal length under the problem constraint.
 Example 2:

 Input: target = 4, nums = [1,4,4]
 Output: 1
 Example 3:

 Input: target = 11, nums = [1,1,1,1,1,1,1,1]
 Output: 0
 */
class MinimumSizeSubarraySum {
  func minSubArrayLen(_ target: Int, _ nums: [Int]) -> Int {
    var currentSum = 0
    var left = 0
    var res = Int.max

    for (right, val) in nums.enumerated() {
      currentSum += val
      while currentSum >= target {
        res = min(right - left + 1, res)
        currentSum -= nums[left]
        left += 1
      }
    }

    return res == Int.max ? 0 : res
  }
}

// 3. Longest Substring Without Repeating Characters — Medium
// One more sliding windows
/*
 Given a string s, find the length of the longest substring without duplicate characters.

 Example 1:

 Input: s = "abcabcbb"
 Output: 3
 Explanation: The answer is "abc", with the length of 3. Note that "bca" and "cab" are also correct answers.
 Example 2:

 Input: s = "bbbbb"
 Output: 1
 Explanation: The answer is "b", with the length of 1.
 Example 3:

 Input: s = "pwwkew"
 Output: 3
 Explanation: The answer is "wke", with the length of 3.
 Notice that the answer must be a substring, "pwke" is a subsequence and not a substring.
 */
class LongestSubstringWithoutRepeatingCharacters {
    func lengthOfLongestSubstring(_ s: String) -> Int {
        guard s.count > 0 else { return 0 }
        var left = 0
        var res = 0
        var lastSeen: [Character: Int] = [:]

        for (index, char) in s.enumerated() {
            if let l = lastSeen[char] {
                left = max(left, l+1)
            }
            lastSeen[char] = index
            res = max(index - left + 1, res)
        }

        return res
    }
}

// 49. Group Anagrams
// I chose Set first but then realised that it should be an array
/*
 Given an array of strings strs, group the anagrams together. You can return the answer in any order.



 Example 1:

 Input: strs = ["eat","tea","tan","ate","nat","bat"]

 Output: [["bat"],["nat","tan"],["ate","eat","tea"]]

 Explanation:

 There is no string in strs that can be rearranged to form "bat".
 The strings "nat" and "tan" are anagrams as they can be rearranged to form each other.
 The strings "ate", "eat", and "tea" are anagrams as they can be rearranged to form each other.
 Example 2:

 Input: strs = [""]

 Output: [[""]]

 Example 3:

 Input: strs = ["a"]

 Output: [["a"]]
 */
class GroupAnagrams {
    func groupAnagrams(_ strs: [String]) -> [[String]] {
        var cache: [[UInt8]: [String]] = [:]

        for str in strs {
            cache[wordTable(str), default: []].append(str)
        }

        return cache.values.map{$0}
    }

    private func wordTable(_ word: String) -> [UInt8] {
        var letterTable: [UInt8] = .init(repeating: 0, count: 26)
        for letterIndex in word.utf8 {
            letterTable[Int(letterIndex-97)] += 1
        }
        return letterTable
    }
}


//424. Longest Repeating Character Replacement — Medium
class  LongestRepeatingCharacterReplacement {
  func characterReplacement(_ s: String, _ k: Int) -> Int {
    var letters: [Int] = .init(repeating: 0, count: 26)
    let A = UInt8(ascii: "A")
    let chars = Array(s.utf8)
    var left = 0
    var res = 0
    for (index, val) in s.utf8.enumerated() {
      letters[Int(val-A)] += 1

      while index - left + 1 - letters.max()! > k {
        letters[Int(chars[left] - A)] -= 1
        left += 1
      }
      res = max(index - left + 1, res)
    }

    return res
  }
}
