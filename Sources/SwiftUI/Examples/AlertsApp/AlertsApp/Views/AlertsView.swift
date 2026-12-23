//
//  AlertsView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import SwiftUI

struct AlertsView: View {
  let viewModel: AlertsViewModel
  var body: some View {
    Group {
      switch viewModel.state {
      case .empty:
        Text("You don't have any alerts yet.")
          .font(.headline)
      case .loading:
        ProgressView()
      case .loaded(let alerts):
        List(alerts) { alert in
          AlertView(alert: alert)
        }
      case .error(let error):
        Text(error.localizedDescription)
          .font(.system(.title, design: .monospaced, weight: .bold))
          .foregroundStyle(.indigo)
          .padding()
      }
    }
    .task {
      await viewModel.loadAlerts()
    }
  }
}

#Preview("Quick") {
  AlertsView(
    viewModel:
      AlertsViewModel(
        repository: MockAlertRepository()
      )
  )
}
#Preview("Slow") {
  AlertsView(
    viewModel:
      AlertsViewModel(
        repository: MockAlertRepository(loadingTime: 5)
      )
  )
}
#Preview("Error") {
  AlertsView(
    viewModel:
      AlertsViewModel(
        repository: MockAlertRepository(error: MockError(message: "Something went wrong"))
      )
  )
}
#Preview("Empty") {
  AlertsView(
    viewModel:
      AlertsViewModel(
        repository: MockAlertRepository(
          alerts: [],
          loadingTime: 1
        )
      )
  )
}
