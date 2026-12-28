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
  private var tickersLookup: [String: TickerInfo] = [:]
  private(set) var connectionState: ConnectionState = .connecting
  private let repository: MarketDataRepository
  private let batchUpdate = BatchUpdate()
  private let throttleDuration: Duration

  init(
    repository: any MarketDataRepository,
    throttleDuration: Duration = .milliseconds(100)
  ) {
    self.repository = repository
    self.throttleDuration = throttleDuration
  }

  func startMonitoring() async {
    do {
      self.tickers = try await repository.getTickers()
        .map(TickerInfo.init)

      self.tickersLookup = Dictionary(
        self.tickers
          .map{ ticker in
            (ticker.name, ticker)
          },
        uniquingKeysWith: { first, _ in first }
      )
      await startListener()

      guard !Task.isCancelled else { return }

      let updates = await batchUpdate.flush()
      updateBatch(updates)
      connectionState = .disconnected
    } catch is CancellationError {
      return
    } catch {
      connectionState = .disconnected
    }
  }

  private func startListener() async {
    await withTaskGroup { group in
      group.addTask {
        for await event in self.repository.events() {
          if Task.isCancelled {
            break
          }
          switch event {
          case .quote(let quoteUpdate):
            await self.batchUpdate.addEvent(quoteUpdate)
          case .connection(let connectionState):
            await self.updateState(connectionState)
          }
        }
      }
      group.addTask { [interval = throttleDuration] in
        while !Task.isCancelled {
          do {
            try await Task.sleep(for: interval)
          } catch {
            return
          }
          let updates = await self.batchUpdate.flush()
          guard !updates.isEmpty else { continue }
          await self.updateBatch(updates)
        }
      }

      await group.next()
      group.cancelAll()
    }
  }

  private func updateBatch(_ batch: [String: QuoteUpdate]) {
    for (key, value) in batch {
      let price = tickersLookup[key]?.price
      price?.price = value.price
      price?.percentageChange = value.percentageChange
    }
  }

  private func updateState(_ state: ConnectionState) {
    self.connectionState = state
  }
}

actor BatchUpdate {
  private var priceUpdateBatch: [String: QuoteUpdate] = [:]

  func addEvent(_ quoteUpdate: QuoteUpdate) {
    priceUpdateBatch[quoteUpdate.symbol] = quoteUpdate
  }

  func flush() -> [String: QuoteUpdate] {
    defer {
      priceUpdateBatch.removeAll()
    }
    return priceUpdateBatch
  }
}
