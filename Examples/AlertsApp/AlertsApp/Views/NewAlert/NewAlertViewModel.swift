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
  private let repository: any AlertRepository

  var canSave: Bool {
    if case .idle = state { return true }
    return false
  }
  
  var error: Error? {
      if case .error(let error) = state {
          return error
      }
      return nil
  }

  func dismissError() {
      guard case .error = state else { return }
      state = .idle
  }

  var isLoading: Bool {
    if case .loading = state {
      return true
    }
    return false
  }


  init(repository: any AlertRepository) {
    self.repository = repository
  }

  func saveAlert(draft: AlertDraft) async -> Alert? {
    guard canSave else { return nil }
    state = .loading
    do {
      let alert = Alert(
        id: UUID(),
        ticker: draft.ticker,
        companyName: draft.ticker,
        price: draft.price,
        currency: draft.currency,
        type: draft.type,
        status: .pending
      )
      let savedAlert = try await repository.saveAlert(alert)
      state = .success
      return savedAlert
    } catch {
      state = .error(error: error)
      return nil
    }
  }
}
