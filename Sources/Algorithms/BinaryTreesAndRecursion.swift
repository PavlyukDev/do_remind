// 104. Maximum Depth of Binary Tree - Easy
// Nice and easy 

// Definition for a binary tree node.
class TreeNode {
  public var val: Int
  public var left: TreeNode?
  public var right: TreeNode?
  public init() { self.val = 0; self.left = nil; self.right = nil; }
  public init(_ val: Int) { self.val = val; self.left = nil; self.right = nil; }
  public init(_ val: Int, _ left: TreeNode?, _ right: TreeNode?) {
    self.val = val
    self.left = left
    self.right = right
  }
}

class MaximumDepthOfBinaryTree {
  func maxDepth(_ root: TreeNode?) -> Int {
    guard let root else { return 0 }

    return max(
      maxDepth(root.left),
      maxDepth(root.right)
    ) + 1
  }
}

// 543. Diameter of Binary Tree
class DiameterOfBinaryTree {
  func diameterOfBinaryTree(_ root: TreeNode?) -> Int {
    var maxRes = 0

    func depthOfTree(_ root: TreeNode?) -> Int {
      guard let root else { return 0 }
      let left = depthOfTree(root.left)
      let right = depthOfTree(root.right)
      maxRes = max(left + right, maxRes)
      return max(left, right) + 1
    }

    _ = depthOfTree(root)
    return maxRes
  }
}

// MARK: - Medium

// 102. Binary Tree Level Order Traversal
// Use Breadth First Search here to capture level by level

/*
Given the root of a binary tree, return the level order traversal of its nodes' values. (i.e., from left to right, level by level).

Example 1:


Input: root = [3,9,20,null,null,15,7]
Output: [[3],[9,20],[15,7]]
Example 2:

Input: root = [1]
Output: [[1]]
Example 3:

Input: root = []
Output: []
*/
class BinaryTreeLevelOrderTraversal {
    func levelOrder(_ root: TreeNode?) -> [[Int]] {
        guard let root else { return [] }
        var res: [[Int]] = []
        var queue: [TreeNode] = [root]
        var head: Int = 0

        while head < queue.count {
            var partialRes: [Int] = []
            let count = queue.count
            for index in head..<count {
                let item = queue[index]
                partialRes.append(item.val)
                if let left = item.left {
                    queue.append(left)
                }
                if let right = item.right {
                    queue.append(right)
                }
            }
            res.append(partialRes)
            head = count
        }

        return res
    }
}
