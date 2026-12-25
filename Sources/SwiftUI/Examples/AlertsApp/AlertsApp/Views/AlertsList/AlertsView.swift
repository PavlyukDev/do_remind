//
//  AlertsView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import SwiftUI

struct AlertsView: View {
  @State private var viewModel: AlertsViewModel
  @State private var isPresentedAlertDetails = false

  init(repository: any AlertRepository) {
    _viewModel = .init(
      initialValue:
        AlertsViewModel(repository: repository)
    )
  }

  var body: some View {
    NavigationStack {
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
      .navigationBarTitleDisplayMode(.inline)
      .navigationTitle("Alerts")
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button {
            isPresentedAlertDetails = true
          } label: {
            Image(systemName: "plus")
          }
        }
      }
    }
    .sheet(isPresented: $isPresentedAlertDetails) {
      isPresentedAlertDetails = false
    } content: {
      NewAlertView(
        repository: viewModel.repository,
        onSave: {
          Task {
            await viewModel.loadAlerts()
          }
        }
      )
    }
    .task {
      await viewModel.loadAlerts()
    }
  }
}

#Preview("Quick") {
  AlertsView(
    repository: MockAlertRepository(),
  )
}
#Preview("Slow") {
  AlertsView(
    repository: MockAlertRepository(loadingTime: 5)
  )
}
#Preview("Error") {
  AlertsView(
    repository: MockAlertRepository(error: MockError(message: "Something went wrong"))
  )
}
#Preview("Empty") {
  AlertsView(
    repository: MockAlertRepository(
      alerts: [],
      loadingTime: 1
    )
  )
}
