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
  @State private var viewModel: NewAlertViewModel
  var onSave: () -> Void

  var isAlertValid: Bool {
    alert.price > 0
    && !alert.ticker.isEmpty
  }

  init(repository: any AlertRepository, onSave: @escaping () -> Void) {
    _viewModel = .init(
      initialValue:
        NewAlertViewModel(repository: repository)
    )
    self.onSave = onSave
  }

  var body: some View {
    ZStack {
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
                save()
              }
              .bold()
              .disabled(!isAlertValid || !viewModel.canSave)
            }
          }
      }
      .alert(error: viewModel.err) {
        Button("OK", role: .cancel) {}
      }
      if viewModel.isLoading {
        LoadingView()
      }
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
    repository: MockAlertRepository(),
    onSave: {}
  )
}
