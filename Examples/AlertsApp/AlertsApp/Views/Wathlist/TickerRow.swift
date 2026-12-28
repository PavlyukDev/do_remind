//
//  TickerRow.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 28.12.26.
//

import SwiftUI

struct TickerRow: View {
  let ticker: TickerInfo

  var body: some View {
    HStack {
      VStack(alignment: .leading) {
        Text(ticker.name)
          .font(.headline)
        Text(ticker.company)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      Spacer()
      TickerPrice(price: ticker.price)
    }
  }
}

struct TickerPrice: View {
  let price: Price

  var body: some View {
    VStack(alignment: .trailing) {
      Text(
        price.price.formatted(
          .currency(code: "usd")
        )
      )
      .fontWeight(.semibold)
      .contentTransition(.symbolEffect)
      .animation(.smooth(duration: 0.25), value: price.price)
      Text(
        "\(price.percentageChange.formatted(.number.precision(.fractionLength(2))))%"
      )
      .foregroundStyle(price.percentageChange > 0 ? .green : .red)
      .contentTransition(.numericText(value: price.percentageChange))
      .animation(.smooth(duration: 0.25), value: price.percentageChange)
    }
    .monospacedDigit()
  }
}
