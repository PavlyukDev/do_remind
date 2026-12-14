# 15. 3Sum

[LeetCode problem](https://leetcode.com/problems/3sum/) · [Swift solution](StackPointersBinarySearch.swift)

## The trick

Initially, I thought I needed three pointers and had to move all three around to find the right combination. The input is not sorted, so I couldn't figure out how to decide which pointer to move.

The trick is to **sort the array first**. We return the values, not the original indices, so we don't lose anything by sorting.

Then the problem becomes a regular Two Sum II problem, just repeated for every possible first element:

```text
a + b + c = 0
b + c = -a
```

1. Fix the first element at index `i`.
2. Set `left = i + 1` and `right = nums.count - 1`.
3. Calculate the sum of all three values:
   - If the sum is smaller than 0, move `left` to get a bigger value.
   - If the sum is bigger than 0, move `right` to get a smaller value.
   - If the sum is 0, save the triplet and move **both** pointers.
4. Repeat for the next fixed element.

The important part is not to stop after finding the first triplet. The same fixed element can be part of multiple valid triplets. Also, different triplets can share elements, so there is no need to remove used indices from the array.

## Dealing with duplicates

My first working solution used a `Set<[Int]>` to store the result. It works, but since the array is already sorted, I can avoid generating duplicates in the first place.

For example:

```text
[-2, -2, 0, 0, 2, 2]
```

- If I already searched for all pairs for the first `-2`, there is no point in fixing the second `-2` again. Skip it when `i > 0 && nums[i] == nums[i - 1]`.
- After finding `[-2, 0, 2]`, move both pointers. If the next values are also `0` and `2`, they would produce exactly the same triplet. Skip repeated values on both sides while `left < right`.

Moving both pointers is safe because for a fixed first value and a fixed left value, there is only one right value that makes the sum zero (and vice versa).

This lets me use an ordinary array for the result instead of a set.

## Complexity

- **Time: O(n²).** Sorting takes O(n log n). For each fixed element, the two pointers only move toward each other, so the inner search takes O(n).
- **Auxiliary space: O(n)** for the sorted copy in my Swift implementation; the pointer search itself uses O(1).
- **Result space: O(k)**, where k is the number of unique triplets (up to O(n²)).

## What to remember

If I see a problem asking for three numbers that add up to a target, I can fix one number and reduce the rest of the problem to Two Sum II. If the original indices don't matter, sorting is a useful tool.

Revisit: derive the approach from scratch, especially the duplicate handling.
