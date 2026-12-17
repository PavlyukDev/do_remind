//
//  CooperativePool.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 17.12.26.
//

import Foundation

actor CooperativePoolActor {
  private(set) var order: [Int] = []

  func update(_ value: Int) {
    order.append(value)
  }
}

func testOrdering() async {
  for i in 0..<10_000 {
    let pool = CooperativePoolActor()

    let first = Task { await pool.update(1) }
    let second = Task { await pool.update(2) }

    await first.value
    await second.value

    let order = await pool.order

    if order == [2, 1] {
      print("Reversed at iteration \(i): \(order)")
      return
    }
  }

  print("No reversed order observed")
}


@globalActor
actor GlobalCooperativePoolActor {
    static let shared = GlobalCooperativePoolActor()
    private init() {}
}

@GlobalCooperativePoolActor // Important!
final class OrderingPool {
    private(set) var order: [Int] = []

    func update(_ value: Int) {
        order.append(value)
    }
}

func testGlobalActorOrdering() async {
  for i in 0..<10_000 {
    let pool = OrderingPool()

    let first = Task { @GlobalCooperativePoolActor in pool.update(1) }
    let second = Task { @GlobalCooperativePoolActor in pool.update(2) }

    await first.value
    await second.value

    let order = await pool.order

    if order == [2, 1] {
      print("Reversed at iteration \(i): \(order)")
      return
    }
  }

  print("No reversed order observed")
}
