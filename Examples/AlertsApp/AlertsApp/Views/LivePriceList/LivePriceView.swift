//
//  LivePriceView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 27.12.26.
//

import SwiftUI

struct LivePriceView: View {
  let alert: Alert
  let priceUpdate: Decimal?

  var body: some View {
    HStack(alignment: .firstTextBaseline) {
      VStack(alignment: .leading) {
        Text(alert.ticker)
          .font(
            .system(
              .headline, design: .monospaced, weight: .semibold)
          )
        HStack {
          Text("Target:")
          Text(
            alert.price.formatted(
              .currency(
                code: alert.currency.rawValue
              )
            ))
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
      }
      Spacer()
      Text(
        (priceUpdate ?? alert.price)
          .formatted(
          .currency(code: alert.currency.rawValue)
        )
      )
      .foregroundStyle(priceUpdate == nil ? .secondary : .primary)
      .font(.system(.title2, design: .rounded, weight: .semibold))
    }
    .padding()
  }
}
