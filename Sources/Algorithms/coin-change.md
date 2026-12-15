# 322. Coin Change

[LeetCode problem](https://leetcode.com/problems/coin-change/) · [Swift solution](DynamicProgramming.swift) · [Tests](../../Tests/AlgorithmsTests/CoinChangeTests.swift)

Given coins worth `[1, 3, 4]`, how few coins do we need to make exactly `6`? We can use each coin value as many times as we like.

Taking the biggest coin first gives `4 + 1 + 1`. But `3 + 3` takes only **two coins**. How can we find that answer without guessing which coin to take first?

## What if we knew the last coin?

Imagine the last coin is worth `3`. We still need to make `6 - 3 = 3`. If we already know how many coins it takes to make that smaller amount, we just add one for the last coin.

That's what the array remembers. **The index is the amount. The value is the fewest coins needed to make it.** For example, `dp[3] = 1` means we can make the amount `3` with one coin.

- `dp[0] = 0` because making zero takes no coins.
- Every other entry starts at `-1`, meaning we haven't found a way to make that amount yet.

## Build the answers from 0 to 6

Each coin has a positive value, so subtracting it always takes us to a smaller amount. By the time we need that answer, we've already worked it out.

| Amount | One best combination | Fewest coins |
| --- | --- | --- |
| 0 | No coins | 0 |
| 1 | 1 | 1 |
| 2 | 1 + 1 | 2 |
| 3 | 3 | 1 |
| 4 | 4 | 1 |
| 5 | 4 + 1 | 2 |
| 6 | 3 + 3 | 2 |

Let's slow down at `current = 6`. The inner loop tries every possible last coin.

| Last coin | Amount left (`rem`) | Coins needed (`cand`) | Best so far (`dp[6]`) |
| --- | --- | --- | --- |
| 1 | 6 − 1 = 5 | dp[5] + 1 = 3 | 3 |
| 3 | 6 − 3 = 3 | dp[3] + 1 = 2 | 2 |
| 4 | 6 − 4 = 2 | dp[2] + 1 = 3 | 2 |

Notice why the Swift code adds `1` even when the coin is worth `4`. We subtract **4 units of value** from the amount and add **1 coin** to the count.

Every solution ends with one of those coins. For each ending, we used the cheapest way to make the rest. Keeping the smallest count gives us the best answer overall.

## What if we can't make the amount?

Try `coins = [2]` and `amount = 3`.

- At `1`, the coin is too big. The first guard skips it because `rem = -1`.
- At `2`, the remainder is zero. We get `dp[0] + 1 = 1`.
- At `3`, the coin fits, but it leaves `1`. The second guard skips it because `dp[1] == -1`.

The array ends up as `[0, -1, 1, -1]`. The last entry tells us the answer is `-1`.

This also explains the special case before calling `min`. If we used `min(-1, 1)` at amount `2`, we'd keep `-1` forever. The first valid count replaces `-1`. After that, we can compare counts normally.

## Cost

For a target of `A` and `C` coin values, we check up to `C` coins per amount and store one count per amount. That takes O(A × C) time and O(A) extra space.
