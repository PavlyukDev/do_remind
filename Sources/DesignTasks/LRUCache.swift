//
//  LRUCache.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 13.12.26.
//

/*
 Design a data structure that follows the constraints of a Least Recently Used (LRU) Cache with a positive integer capacity.
 • get(key: Int) -> Int: Return the value of the key if it exists, otherwise return -1.
 • put(key: Int, value: Int): Update or insert the value. If the cache exceeds capacity, evict the least recently used key.
 • Both operations must run in O(1) average time complexity.
 */

final class LRUCache {
  private final class Node {
    let key: Int
    var value: Int
    weak var prev: Node?
    var next: Node?

    init(key: Int, value: Int) {
      self.key = key
      self.value = value
    }
  }

  let capacity: Int
  private var cache: [Int: Node] = [:]
  private var head: Node?
  private var tail: Node?

  init(capacity: Int) {
    self.capacity = capacity
  }

  func get(key: Int) -> Int {
    guard let node = cache[key] else { return -1 }
    updateHead(node)
    return node.value
  }

  func put(key: Int, value: Int) {
    if let node = cache[key] {
      node.value = value
      updateHead(node)
      if node.next == nil {

      }
      return
    }

    let node = Node(key: key, value: value)
    cache[key] = node
    insertHead(node)

    if let tail, cache.count > capacity {
      self.tail = tail.prev
      unlick(tail)
      cache.removeValue(forKey: tail.key)
    }
  }

  private func unlick(_ node: Node) {
    node.next?.prev = node.prev
    node.prev?.next = node.next

    node.prev = nil
    node.next = nil
  }

  private func insertHead(_ node: Node) {
    node.next = head
    head?.prev = node
    head = node
    if tail == nil {
      tail = node
    }
  }

  private func updateHead(_ node: Node) {
    guard node !== head else { return }

    if node.next == nil {
      tail = node.prev
    }
    unlick(node)
    insertHead(node)
  }
}
