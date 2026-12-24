//
//  AlertView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import SwiftUI

struct AlertView: View {
  let alert: Alert
  var body: some View {
    HStack {
      VStack(alignment: .leading) {
        Text(alert.ticker)
          .bold()
        Text(alert.companyName)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      Spacer()
      VStack(alignment: .trailing) {
        Text(
          alert.price
            .formatted(
              .currency(code: alert.currency.rawValue)
            )
        )
        .bold()
        Text(alert.type.value)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      VStack{
        Text(alert.status.value)
          .font(.system(.subheadline, design: .monospaced, weight: .bold))
          .foregroundStyle(Color(red: 0.08, green: 0.50, blue: 0.24))
          .padding(.horizontal, 8)
          .padding(.vertical, 6)
          .background(
            Color(red: 0.90, green: 0.96, blue: 0.91),
            in: Capsule()
          )
      }
    }
    .padding([.top, .bottom], 10)
  }
}


#Preview {
    AlertView(alert: Alert(
      id: UUID(),
      ticker: "AAPL",
      companyName: "Apple",
      price: 200,
      currency: .usd,
      type: .above,
      status: .active
    ))
    .padding()
}
