//
//  WatchlistViewModel.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 28.12.26.
//

import SwiftUI


@MainActor
@Observable
class Price {
  var price: Decimal
  var percentageChange: Double

  init(price: Decimal, percentageChange: Double) {
    self.price = price
    self.percentageChange = percentageChange
  }
}

@MainActor
class TickerInfo {
  let name: String
  let company: String
  let price: Price

  init(name: String, company: String, price: Price) {
    self.name = name
    self.company = company
    self.price = price
  }

  init(ticker: Ticker) {
    self.name = ticker.name
    self.company = ticker.company
    self.price = Price(price: ticker.price, percentageChange: 0)
  }
}

extension ConnectionState {
  var localizeDescription: String {
    switch self {
    case .connecting:
      return "Connecting"
    case .connected:
      return "Connected"
    case .disconnected:
      return "Disconnected"
    }
  }
}

@Observable
@MainActor
class WatchlistViewModel: Sendable {
  private(set) var tickers: [TickerInfo] = []
  private(set) var connectionStatus: ConnectionState = .connecting
  private let repository: MarketDataRepository

  init(repository: any MarketDataRepository) {
    self.repository = repository
  }

  func startMonitoring() async {
    do {
      self.tickers = try await repository.getTickers().map({ ticker in
        TickerInfo(ticker: ticker)
      })
      for await event in repository.events() {
        processEvent(event)
      }
    } catch {
      connectionStatus = .disconnected
    }
  }

  private func processEvent(_ event: MarketEvent) {
    switch event {
    case .quote(let quoteUpdate):
      let price = tickers.first(where: { $0.name == quoteUpdate.symbol} )?.price
      price?.price = quoteUpdate.price
      price?.percentageChange = quoteUpdate.percentageChange
    case .connection(let connectionState):
      self.connectionStatus = connectionState
    }
  }
}
