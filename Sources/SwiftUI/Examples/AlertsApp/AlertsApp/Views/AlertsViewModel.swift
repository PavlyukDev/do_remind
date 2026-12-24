//
//  AlertsViewModel.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import Observation

@Observable
final class AlertsViewModel {
  enum State {
    case empty
    case loading
    case error(error: Error)
    case loaded(alerts: [Alert])
  }
  let repository: any AlertRepository
  var state: State = .empty

  init(repository: any AlertRepository) {
    self.repository = repository
  }

  func loadAlerts() async {
    state = .loading
    do {
      let alerts =  try await repository.getAlerts()
      if alerts.isEmpty {
        state = .empty
      } else {
        state = .loaded(alerts: alerts)
      }

    } catch {
      state = .error(error: error)
    }
  }

  func saveAlert(alert: Alert) async throws {
    try await repository.saveAlert(alert)
    await loadAlerts()
  }
}
