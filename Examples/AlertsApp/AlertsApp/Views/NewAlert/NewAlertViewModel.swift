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
  private let sheetMode: SheetMode

  var draftAlert: AlertDraft

  var isEditMode: Bool {
    if case .add = sheetMode { return false }
    return true
  }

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

  var title: String {
    if case .add = sheetMode { return "New Alert" }
    return "Edit"
  }

  init(repository: any AlertRepository, sheetMode: SheetMode) {
    self.repository = repository
    self.sheetMode = sheetMode
    switch sheetMode {
    case .add:
      self.draftAlert = AlertDraft()
    case .edit(let alert):
      self.draftAlert = AlertDraft(alert)
    }
  }

  func saveAlert() async -> Alert? {
    guard canSave else { return nil }
    state = .loading
    do {
      let savedAlert: Alert
      switch sheetMode {
      case .add:
        let alert = Alert(
          id: UUID(),
          ticker: draftAlert.normalizedTicker,
          companyName: draftAlert.normalizedTicker,
          price: draftAlert.price,
          currency: draftAlert.currency,
          type: draftAlert.type,
          status: .pending
        )
        savedAlert = try await repository.saveAlert(alert)
      case .edit(var updated):
        updated.price = draftAlert.price
        savedAlert = updated
        try await repository.updateAlert(updated)
      }

      state = .success
      return savedAlert
    } catch {
      state = .error(error: error)
      return nil
    }
  }
}
