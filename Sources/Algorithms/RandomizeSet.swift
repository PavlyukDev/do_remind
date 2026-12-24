//
//  RandomizeSet.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 24.12.26.
//


class RandomizedSet {
  private var map: [Int: Int] = [:]
  private var values: [Int] = []

  init() {}

  func insert(_ val: Int) -> Bool {
    if map[val] != nil { return false }
    values.append(val)
    map[val] = values.count - 1
    return true
  }

  func remove(_ val: Int) -> Bool {
    guard let index = map.removeValue(forKey: val) else { return false }
    if index != values.count - 1 {
      values.swapAt(index, values.count - 1)
      map[values[index]] = index
    }
    values.removeLast()

    return true
  }

  func getRandom() -> Int {
    return values[Int.random(in: 0..<values.count)]
  }
}

/**
 * Your RandomizedSet object will be instantiated and called as such:
 * let obj = RandomizedSet()
 * let ret_1: Bool = obj.insert(val)
 * let ret_2: Bool = obj.remove(val)
 * let ret_3: Int = obj.getRandom()
 */
