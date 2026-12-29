//
//  WatchlistViewModelTests.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 29.12.26.
//

import Testing
import Foundation
@testable import AlertsApp



private final class MockMarketData: MarketDataRepository {
  let tickers: [AlertsApp.Ticker]
  let monitoringStarted = AsyncStream<Void>.makeStream()

  init(tickers: [AlertsApp.Ticker] = []) {
    self.tickers = tickers
  }

  func getTickers() async throws -> [AlertsApp.Ticker] {
    return tickers
  }
  let eventStream = AsyncStream<AlertsApp.MarketEvent>.makeStream()

  func events() -> AsyncStream<AlertsApp.MarketEvent> {
    monitoringStarted.continuation.yield(())
    monitoringStarted.continuation.finish()
    return eventStream.stream
  }
}

@MainActor
struct WatchlistViewModelTests {
  private func marketData() -> MockMarketData {
    MockMarketData(
      tickers: [
        Ticker(name: "AAPL", company: "Apple", price: 350)
      ]
    )
  }

  @Test func testTickersAreRequested() async throws {
    let marketData = marketData()
    let viewModel = WatchlistViewModel(
      repository: marketData
    )
    marketData.eventStream.continuation.finish()
    await viewModel.startMonitoring()
    let ticker = try #require(viewModel.tickers.first)
    #expect(ticker.name == "AAPL")
    #expect(ticker.company == "Apple")
    #expect(ticker.price.price == 350)
  }


  @Test func testPriceUpdateAreReceived() async throws {
    let marketData = marketData()
    let viewModel = WatchlistViewModel(
      repository: marketData
    )
    marketData.eventStream.continuation.yield(
      MarketEvent.quote(QuoteUpdate(symbol: "AAPL", price: 300, percentageChange: 0.10))
    )
    marketData.eventStream.continuation.finish()
    await viewModel.startMonitoring()
    let ticker = try #require(viewModel.tickers.first)
    #expect(ticker.name == "AAPL")
    #expect(ticker.company == "Apple")
    #expect(ticker.price.price == 300)
  }

  @Test func testMonitoringIsCanceled() async throws {
    let marketData = marketData()
    let viewModel = WatchlistViewModel(
      repository: marketData
    )
    await confirmation("Receive cancelation") { confirmation in
      marketData.eventStream.continuation.onTermination = { reason in
        #expect(reason == .cancelled)
        confirmation()
      }
      marketData.eventStream.continuation.yield(
        MarketEvent.quote(QuoteUpdate(symbol: "AAPL", price: 300, percentageChange: 0.10))
      )
      let task = Task {
        await viewModel.startMonitoring()
      }
      for await _ in marketData.monitoringStarted.stream {
          break
      }

      task.cancel()
      await task.value

    }
  }
}
