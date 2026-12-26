//
//  AlertsViewModel.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//

import Observation

@MainActor
@Observable
final class AlertsViewModel {
  enum LoadState {
    case idle
    case loading
    case loaded
    case failed(Error)
  }
  let repository: any AlertRepository
  private(set) var alerts: [Alert] = []
  private(set) var loadState: LoadState = .idle
  var error: Error?

  init(repository: any AlertRepository) {
    self.repository = repository
  }

  func loadAlerts() async {
    loadState = .loading
    do {
      let alerts =  try await repository.getAlerts()
      self.alerts = alerts
      loadState = .loaded
    } catch {
      loadState = .failed(error)
    }
  }

  func didSave(_ alert: Alert) {
    if let index = alerts.firstIndex(where: {
      $0.id == alert.id
    }) {
      alerts[index] = alert
    } else {
      alerts.append(alert)
    }
  }

  func delete(_ alert: Alert) async {
    if let index = alerts.firstIndex(where: {
      $0.id == alert.id
    }) {
      do {
        alerts.remove(at: index)
        try await repository.deleteAlert(alert)
      } catch {
        if alerts.indices.contains(index) {
          alerts.insert(alert, at: index)
        } else {
          alerts.append(alert)
        }
        self.error = error
        // notify the UI, maybe an alert
      }
    }
  }
}
