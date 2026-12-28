//
//  MarketDataRepository.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 28.12.26.
//
import Foundation

struct Ticker: Sendable {
  let name: String
  let company: String
  let price: Decimal
}

struct QuoteUpdate: Sendable {
  let symbol: String
  let price: Decimal
  let percentageChange: Double
}

enum ConnectionState: Sendable {
  case connecting
  case connected
  case disconnected
}

enum MarketEvent: Sendable {
  case quote(QuoteUpdate)
  case connection(ConnectionState)
}

protocol MarketDataRepository: Sendable {
  func getTickers() async throws -> [Ticker]
  func events() -> AsyncStream<MarketEvent>
}
