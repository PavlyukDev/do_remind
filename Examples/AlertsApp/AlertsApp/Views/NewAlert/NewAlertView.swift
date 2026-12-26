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
  var status: Alert.Status = .pending

  internal init(
    ticker: String = "",
    price: Decimal = 0,
    currency: Alert.Currency = .usd,
    type: Alert.AlerType = .above)
  {
    self.ticker = ticker
    self.price = price
    self.currency = currency
    self.type = type
  }

  init(_ alert: Alert) {
    self.ticker = alert.ticker
    self.price = alert.price
    self.currency = alert.currency
    self.type = alert.type
    self.status = alert.status
  }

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
  

  init(
    repository: any AlertRepository,
    sheetMode: SheetMode,
    onSave: @escaping (Alert) -> Void) {
      _viewModel = .init(
        initialValue:
          NewAlertViewModel(repository: repository, sheetMode: sheetMode)
      )
      self.onSave = onSave
    }

  var body: some View {
    ZStack {
      NavigationStack {
        AlertDetailsView(alert: $viewModel.draftAlert, isEditMode: viewModel.isEditMode)
          .navigationTitle(viewModel.title)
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
              .disabled(!viewModel.draftAlert.isValid || !viewModel.canSave)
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
      if let saved = await viewModel.saveAlert() {
        self.onSave(saved)
        self.dismiss()
      }
    }
  }
}

#Preview {
  NewAlertView(
    repository: MockAlertRepository(),
    sheetMode: .add,
    onSave: { _ in }
  )
}
