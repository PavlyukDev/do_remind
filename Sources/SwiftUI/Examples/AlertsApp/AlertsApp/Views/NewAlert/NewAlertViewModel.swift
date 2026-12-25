//
//  NewAlertState.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 25.12.26.
//

import Observation
import SwiftUI

@MainActor
@Observable
final class NewAlertViewModel {
  enum NewAlertState {
    case idle
    case loading
    case success
    case error(error: Error)
  }

  private(set) var state: NewAlertState = .idle

  var canSave: Bool {
    if case .idle = state { return true }
    return false
  }

  var err: Binding<Error?> {
    Binding(
      get: { self.error },
      set: { error in
        if error == nil, case .error = self.state {
          self.state = .idle
        }
      }
    )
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
    guard canSave else { return false }
    state = .loading
    do {
      try await repository.saveAlert(alert)
      state = .success
      return true
    } catch {
      state = .error(error: error)
      return false
    }
  }
}
