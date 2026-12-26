//
//  NewAlertView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 24.12.26.
//

import SwiftUI

struct AlertDraft {
  var ticker = ""
  var price: Decimal = 0
  var currency: Alert.Currency = .usd
  var type: Alert.AlerType = .above

  var normalizedTicker: String {
    ticker
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .uppercased()
  }

  var isValid: Bool {
    !normalizedTicker.isEmpty && price > 0
  }
}

struct NewAlertView: View {
  @Environment(\.dismiss)
  private var dismiss
  @State
  private var alert: AlertDraft = .init()
  @State
  private var viewModel: NewAlertViewModel
  private var savingError: Binding<Error?> {
    Binding(
      get: { viewModel.error },
      set: { error in
        if error == nil {
          viewModel.dismissError()
        }
      }
    )
  }
  var onSave: (Alert) -> Void
  

  init(repository: any AlertRepository, onSave: @escaping (Alert) -> Void) {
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
              .disabled(!alert.isValid || !viewModel.canSave)
            }
          }
      }
      .alert(error: savingError) {
        Button("OK", role: .cancel) {}
      }
      .interactiveDismissDisabled(viewModel.isLoading)
      if viewModel.isLoading {
        LoadingView()
      }
    }
  }

  func save() {
    Task {
      if let saved = await viewModel.saveAlert(draft: alert) {
        self.onSave(saved)
        self.dismiss()
      }
    }
  }
}

#Preview {
  NewAlertView(
    repository: MockAlertRepository(),
    onSave: { _ in }
  )
}
