//
//  AlertRepository.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//
import Foundation

struct Alert: Identifiable {
  enum Currency: String {
    case usd
    case eur
  }

  enum AlerType {
    case above
    case below

    var value: String {
      switch self {
      case .above:
        return "Above"
      case .below:
        return "Below"
      }
    }
  }

  enum Status {
    case active
    case triggered

    var value: String {
      switch self {
      case .active:
        return "Active"
      case .triggered:
        return "Triggered"
      }
    }
  }

  let id: UUID
  let ticker: String
  let companyName: String
  let price: Decimal
  let currency: Currency
  let type: AlerType
  let status: Status
}

protocol AlertRepository {
  func getAlerts() async throws -> [Alert]
}


