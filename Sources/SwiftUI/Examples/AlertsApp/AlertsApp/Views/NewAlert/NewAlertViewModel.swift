//
//  NewAlertState.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 25.12.26.
//

import Observation
import SwiftUI

@Observable
class NewAlertViewModel {
  enum NewAlertState {
    case idle
    case loading
    case success
    case error(error: Error)
  }

  var state: NewAlertState = .idle
  var saveError: Error?

  var err: Binding<Error?> {
    Binding {
      return self.error
    } set: { _ in
      // do nothing
    }
  }

  private var error: Error? {
    if case .error(let error) = state {
      return error
    }
    return nil
  }

  var isLoading: Bool {
    if case .loading = state {
      return true
    }
    return false
  }

  let repository: any AlertRepository

  init(repository: any AlertRepository) {
    self.repository = repository
  }

  func saveAlert(alert: Alert) async -> Bool {
    saveError = nil
    state = .loading
    do {
      try await repository.saveAlert(alert)
      state = .success
      return true
    } catch {
      state = .error(error: error)
      saveError = error
      return false
    }
  }
}
