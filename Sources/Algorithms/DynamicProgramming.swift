//
//  DynamicProgramming.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 15.12.26.
//
// 322. Coin Change
class CoinChange {
  func coinChange(_ coins: [Int], _ amount: Int) -> Int {
    var dp: [Int] = .init(repeating: -1, count: amount + 1)
    dp[0] = 0
    for current in 0...amount {
      for coin in coins {
        let rem = current - coin
        guard rem >= 0 else { continue }
        guard dp[rem] != -1 else { continue }

        let cand = dp[rem] + 1
        if dp[current] == -1 {
          dp[current] = cand
        } else {
          dp[current] = min(dp[current], cand)
        }
      }
    }

    return dp.last!
  }
}
