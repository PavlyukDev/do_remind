//
//  AlertListView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import SwiftUI

struct AlertsScreen: View {
  @Environment(\.alertRepository) private var repository
  @Environment(\.marketDataRepository) private var marketDataRepository
  var body: some View {
    TabView {
      Tab("Alerts", systemImage: "waveform.path.ecg", content: {
        AlertListView(repository: repository)
      })
      Tab("Live", systemImage: "globe", content: {
        LivePriceListView(repository: repository)
      })
      Tab("Watchlist", systemImage: "") {
        WatchlistView(repository: marketDataRepository)
      }
    }
  }
}

enum SheetMode: Identifiable {
  case add
  case edit(alert: Alert)

  var id: String {
    switch self {
    case .add:
      return "add"
    case .edit(let alert):
      return alert.id.uuidString
    }
  }

  var alert: Alert? {
    switch self {
    case .add:
      return nil
    case .edit(let alert):
      return alert
    }
  }
}

struct AlertListView: View {
  @State private var viewModel: AlertsViewModel
  @State private var sheetMode: SheetMode?
  @State private var presentDeleteAlert: Alert?

  init(repository: any AlertRepository) {
    _viewModel = .init(
      initialValue:
        AlertsViewModel(repository: repository)
    )
  }

  var body: some View {
    NavigationStack {
      Group {
        switch viewModel.loadState {
        case .loading:
          ProgressView()
        case .loaded,
            .idle:
          if viewModel.alerts.isEmpty {
            Text("You don't have any alerts yet.")
              .font(.headline)
          } else {
            List(viewModel.alerts) { alert in
              Button {
                sheetMode = .edit(alert: alert)
              } label: {
                AlertView(alert: alert)
              }
              .tint(.primary)
              .swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                  presentDeleteAlert = alert
                } label: {
                  Label("Delete", systemImage: "trash")
                }
              }
            }
          }
        case .failed(let error):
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
            sheetMode = .add
          } label: {
            Image(systemName: "plus")
          }
        }
      }
      .alert(error: $viewModel.error) { }
      .alert("Are you sure?", item: $presentDeleteAlert) { alert in
        Button("Delete", role: .destructive) {
          Task {
            await viewModel.delete(alert)
          }
        }
        Button("Cancel", role: .cancel) { }
      }
    }
    .sheet(item: $sheetMode) { mode in
      NewAlertView(
        repository: viewModel.repository,
        sheetMode: mode,
        onSave: { alert in
          viewModel.didSave(alert)
        }
      )
    }
    .task {
      await viewModel.loadAlerts()
    }
  }
}

#Preview("Quick") {
  AlertListView(
    repository: MockAlertRepository(),
  )
}
#Preview("Slow") {
  AlertListView(
    repository: MockAlertRepository(loadingTime: 5)
  )
}
#Preview("Error") {
  AlertListView(
    repository: MockAlertRepository(error: MockError(message: "Something went wrong"))
  )
}
#Preview("Empty") {
  AlertListView(
    repository: MockAlertRepository(
      alerts: [],
      loadingTime: 1
    )
  )
}
