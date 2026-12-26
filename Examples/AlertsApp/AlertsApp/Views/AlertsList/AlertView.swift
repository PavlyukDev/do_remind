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
        AlertStatusView(status: alert.status)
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
