//
//  InstantRunoffVoting.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 21.12.26.
//

/*
 Requirements
 Given a collection of ballots containing candidates ranked by preference:
 1. Count the first preference of each ballot.
 2. If a candidate receives more than 50% of the votes, declare them the winner.
 3. Otherwise, eliminate the candidate with the fewest votes.
 4. Redistribute their votes according to the next remaining preference.
 5. Repeat until a winner is found.
 Do not modify the original ballots. Resolve elimination ties alphabetically, eliminating the alphabetically first tied candidate.
 Example
 let ballots = [
     ["A", "B", "C"],
     ["A", "C", "B"],
     ["B", "A", "C"],
     ["B", "C", "A"],
     ["C", "B", "A"]
 ]

 Round 1: A = 2, B = 2, C = 1. Eliminate C.

 Round 2: A = 2, B = 3. B wins.
 */

class InstantRunoffVoting {
  func findWinner(_ ballots: [[String]]) -> String? {
    guard !ballots.isEmpty else { return nil }
    var cache: [String: Int] = [:]
    ballots[0].forEach { str in
      cache[str] = 0
    }

    var eliminated: Set<String> = []

    while !cache.isEmpty {
      cache = cache.mapValues { _ in 0 }
      countVotes(ballots, cache: &cache, eliminated: eliminated)

      if let element = cache.max(by: { $0.value < $1.value }),
         element.value > ballots.count / 2 {
        return element.key
      } else if let element = cache.min(by: { first, second in
        if first.value == second.value {
          return first.key < second.key
        }
        return first.value < second.value
      }) {
        eliminated.insert(element.key)
        cache.removeValue(forKey: element.key)
      }
    }

    return nil
  }

  func countVotes(_ ballots: [[String]], cache: inout [String: Int], eliminated: Set<String>) {
    for ballot in ballots {
      if let winner = ballot.first(where: { !eliminated.contains($0) }) {
        cache[winner, default: 0] += 1
      }
    }
  }
}
