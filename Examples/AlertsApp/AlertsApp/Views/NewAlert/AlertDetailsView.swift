//
//  AlertDetailsView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 24.12.26.
//

import SwiftUI

struct AlertDetailsView: View {
  @Binding var alert: AlertDraft
  let isEditMode: Bool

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
            .allowsHitTesting(!isEditMode)
        }
      }
      Section("CONDITION") {
        if isEditMode {
          LabeledContent("Direction", value: alert.type.value)
            .tint(.primary)
        } else {
          Picker("Direction", selection: $alert.type) {
            ForEach(Alert.AlerType.allCases) { type in
              Text(type.value).tag(type)
            }
          }
          .tint(.primary)
        }
        LabeledContent("Target price") {
          TextField("Price", value: $alert.price, format: .currency(code: alert.currency.rawValue))
            .multilineTextAlignment(.trailing)
            .keyboardType(.decimalPad)
        }
        if isEditMode {
          LabeledContent("Currency", value: alert.currency.rawValue)
            .tint(.primary)
        } else {
          Picker("Currency", selection: $alert.currency) {
            ForEach(Alert.Currency.allCases) { currency in
              Text(currency.rawValue)
            }
          }
          .tint(.primary)
        }
        if alert.status != .pending {
          LabeledContent("Status") {
            AlertStatusView(status: alert.status)
          }
        }
      }
    }
  }
}

#Preview {
  AlertDetailsView(alert: .constant(AlertDraft()), isEditMode: true)
  AlertDetailsView(alert: .constant(AlertDraft()), isEditMode: false)
}
