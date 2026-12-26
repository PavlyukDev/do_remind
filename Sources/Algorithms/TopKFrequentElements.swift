//
//  TopKFrequentElements.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 26.12.26.
//

// 347. Top K Frequent Elements


class TopKFrequentElements {
  func topKFrequent(_ nums: [Int], _ k: Int) -> [Int] {
    var uniqueElements: [Int: Int] = [:]

    for num in nums {
      uniqueElements[num, default: 0] += 1
    }

    let sordeArray = uniqueElements.sorted { first, second in
      first.value > second.value
    }

    return sordeArray.prefix(k).map { element in
      element.key
    }
  }
}
