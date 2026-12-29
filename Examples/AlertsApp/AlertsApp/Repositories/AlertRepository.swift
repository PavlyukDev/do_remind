//
//  AlertRepository.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 23.12.26.
//
import Foundation

struct PriceUpdate: Sendable, Identifiable {
  let ticker: String
  let oldPrice: Decimal
  let currentPrice: Decimal

  var id: String {
    ticker
  }
}

struct Alert: Identifiable {
  static func empty() -> Alert {
    Alert(
      id: UUID(),
      ticker: "",
      companyName: "",
      price: 0,
      currency: .usd,
      type: .above,
      status: .pending
    )
  }

  enum Currency: String, CaseIterable, Identifiable {
    case usd
    case eur

    var id: Self { self }
  }

  enum AlerType: CaseIterable, Identifiable  {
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
    
    var id: Self { self }
  }

  enum Status {
    case pending
    case active
    case triggered

    var value: String {
      switch self {
      case .active:
        return "Active"
      case .triggered:
        return "Triggered"
      case .pending:
        return "Pending"
      }
    }
  }

  let id: UUID
  var ticker: String
  var companyName: String
  var price: Decimal
  var currency: Currency
  var type: AlerType
  var status: Status
}

protocol AlertRepository: Sendable {
  func getAlerts() async throws -> [Alert]
  func saveAlert(_ alert: Alert) async throws -> Alert
  func updateAlert(_ alert: Alert) async throws
  func deleteAlert(_ alert: Alert) async throws

  // Split
  func startMonitoring() async throws -> AsyncStream<PriceUpdate>
}
