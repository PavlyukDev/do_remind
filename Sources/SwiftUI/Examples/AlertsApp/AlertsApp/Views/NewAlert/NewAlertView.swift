//
//  NewAlertView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 24.12.26.
//

import SwiftUI

struct NewAlertView: View {
  @Environment(\.dismiss)
  private var dismiss
  @State
  private var alert: Alert = .empty()
  var viewModel: NewAlertViewModel
  var onSave: () -> Void

  var isAlertValid: Bool {
    alert.price > 0
    && !alert.ticker.isEmpty
  }

  var body: some View {
    NavigationStack {
      ZStack {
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
                save()
              }
              .bold()
              .disabled(!isAlertValid)
            }
          }
        if viewModel.isLoading {
          LoadingView()
        }
      }
    }
    .alert(error: viewModel.err) {
      Button("OK", role: .cancel) {}
    }
  }

  func save() {
    Task {
      if await viewModel.saveAlert(alert: alert) {
        self.onSave()
        self.dismiss()
      }
    }
  }
}

#Preview {
  NewAlertView(
    viewModel:
      NewAlertViewModel(repository: MockAlertRepository()),
    onSave: {}
  )
}
