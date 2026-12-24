//
//  NewAlertView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 24.12.26.
//

import SwiftUI

struct NewAlertView: View {
  @Environment(\.dismiss) private var dismiss
  let viewModel: AlertsViewModel
  @State private var alert: Alert = .empty()

  var body: some View {
    NavigationStack {
      AlertDetailsView(alert: $alert)
        .navigationTitle("New Alert")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
              dismiss()
            }
          }
          ToolbarItem(placement: .confirmationAction) {
            Button("Save") {
              Task {
                try? await viewModel.saveAlert(alert: alert)
              }
              dismiss()
            }
            .bold()
          }
        }
    }
  }
}
