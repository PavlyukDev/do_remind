//
//  AlertDetailsView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 24.12.26.
//

import SwiftUI

struct AlertDetailsView: View {
  @Binding var alert: AlertDraft

  var body: some View {
    Form {
      Section("STOCK") {
        LabeledContent("Symbol") {
          TextField("Symbol", text: $alert.ticker)
            .font(
              .system(
                .title3,
                design: .monospaced,
                weight: .bold)
            )
            .multilineTextAlignment(.trailing)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
        }
      }
      Section("CONDITION") {
        Picker("Direction", selection: $alert.type) {
          ForEach(Alert.AlerType.allCases) { type in
            Text(type.value)
          }
        }.tint(.primary)
        LabeledContent("Target price") {
          TextField("Price", value: $alert.price, format: .currency(code: alert.currency.rawValue))
            .multilineTextAlignment(.trailing)
            .keyboardType(.decimalPad)
        }
        Picker("Currency", selection: $alert.currency) {
          ForEach(Alert.Currency.allCases) { currency in
            Text(currency.rawValue)
          }
        }.tint(.primary)
      }
    }
  }
}

#Preview {
  AlertDetailsView(alert: .constant(AlertDraft()))
}
