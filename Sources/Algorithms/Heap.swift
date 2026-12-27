//
//  Heap.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 27.12.26.
//


/*
 let parent = (i - 1) / 2 // for i > 0
 let left = 2 * i + 1
 let right = 2 * i + 2
 */

struct Heap<Element> {
  private let sort: (Element, Element) -> Bool
  private var items: [Element] = []

  init(sort: @escaping (Element, Element) -> Bool) {
    self.sort = sort
  }

  var count: Int {
    items.count
  }

  var isEmpty: Bool {
    items.isEmpty
  }

  func peek() -> Element? {
    items.first
  }

  mutating func insert(_ element: Element) {
    var index = items.count
    items.append(element)
    while index > 0 {
      let parentIndex = (index-1)/2
      if sort(element, items[parentIndex]) {
        items.swapAt(parentIndex, index)
        index = parentIndex
      } else {
        break
      }
    }
  }

  mutating func pop() -> Element? {
    guard !items.isEmpty else { return nil }

    if items.count == 1 {
      return items.removeLast()
    }
    items.swapAt(0, items.count - 1)
    let result = items.removeLast()

    var index = 0
    while true {
      let left = 2 * index + 1
      let right = 2 * index + 2
      var candidate = index

      if left < items.count, sort(items[left], items[candidate]) {
        candidate = left
      }
      if right < items.count, sort(items[right], items[candidate]) {
        candidate = right
      }

      if candidate == index {
        break
      }
      items.swapAt(index, candidate)
      index = candidate
    }

    return result
  }
}
