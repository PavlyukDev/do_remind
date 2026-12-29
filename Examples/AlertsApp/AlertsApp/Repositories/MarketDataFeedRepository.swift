//
//  MarketDataFeedRepository.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 29.12.26.
//


import Foundation

protocol MarketDataFeed: Sendable {
    func subscribe(to symbol: String) async -> AsyncStream<PriceUpdate>
    func unsubscribe(from symbol: String) async
}

actor MarketDataFeedRepository {
  enum SubscriptionState {
    case subscribing(Task<AsyncStream<PriceUpdate>, Never>)
    case subscribed(AsyncStream<PriceUpdate>)
    case unsubscribing(Task<Void, Never>)
  }

  private var subscribers: [String: [UUID: AsyncStream<PriceUpdate>.Continuation]] = [:]
  private var subscriptions: [String: Task<Void, Never>] = [:]
  private var subscribingTasks: [String: SubscriptionState] = [:]

  private let marketDataFeed: any MarketDataFeed

  init(marketDataFeed: any MarketDataFeed) {
    self.marketDataFeed = marketDataFeed
  }

  func subscribe(ticker: String) async -> AsyncStream<PriceUpdate> {
    let (stream, continuation) = AsyncStream<PriceUpdate>.makeStream()
    let id = UUID()
    subscribers[ticker, default: [:]][id] = continuation
    continuation.onTermination = { [weak self] _ in
      Task {
        await self?.removeSubscriber(id, for: ticker)
      }
    }

    startConsumerIfNeeded(ticker)
    return stream
  }

  private func startConsumerIfNeeded(_ ticker: String) {
    guard subscriptions[ticker] == nil,
          subscribers[ticker]?.isEmpty == false else { return }

    subscriptions[ticker] = Task {
      guard let stream = await self.tryToSubscribe(ticker),
            !Task.isCancelled else { return }

      for await update in stream {
        guard !Task.isCancelled else { return }
        subscribers[ticker]?.values.forEach { continuation in
          continuation.yield(update)
        }
      }

      // An unexpected upstream completion requires a fresh subscription.
      if !Task.isCancelled {
        tryToUnsubscribe(ticker)
        startConsumerIfNeeded(ticker)
      }
    }
  }

  private func removeSubscriber(_ id: UUID, for ticker: String) {
    guard subscribers[ticker]?.removeValue(forKey: id) != nil else { return }
    if subscribers[ticker]?.isEmpty == true {
      subscribers.removeValue(forKey: ticker)
      tryToUnsubscribe(ticker)
    }
  }

  private func tryToSubscribe(_ ticker: String) async -> AsyncStream<PriceUpdate>? {
    while !Task.isCancelled {
      let task: Task<AsyncStream<PriceUpdate>, Never>

      switch subscribingTasks[ticker] {
      case nil:
        task = Task {
          await marketDataFeed.subscribe(to: ticker)
        }
        subscribingTasks[ticker] = .subscribing(task)
      case .subscribing(let existingTask):
        task = existingTask
      case .subscribed(let stream):
        return stream
      case .unsubscribing(let task):
        await task.value
        continue
      }

      let stream = await task.value
      // An unsubscribe may have replaced this state while we were suspended.
      if case .subscribing(let storedTask) = subscribingTasks[ticker],
         storedTask == task {
        subscribingTasks[ticker] = .subscribed(stream)
      }
      return Task.isCancelled ? nil : stream
    }
    return nil
  }

  private func tryToUnsubscribe(_ ticker: String) {
    // Cancel and remove the old consumer before the actor can suspend.
    cleanTicker(ticker)

    let pendingSubscription: Task<AsyncStream<PriceUpdate>, Never>?
    switch subscribingTasks[ticker] {
    case nil, .unsubscribing:
      return
    case .subscribing(let task):
      pendingSubscription = task
    case .subscribed:
      pendingSubscription = nil
    }

    let task = Task {
      // The backend must finish subscribing before we send an unsubscribe.
      if let pendingSubscription {
        _ = await pendingSubscription.value
      }
      await marketDataFeed.unsubscribe(from: ticker)
      // Publish completion before waiters on this task can proceed.
      subscribingTasks.removeValue(forKey: ticker)
    }
    subscribingTasks[ticker] = .unsubscribing(task)
  }

  private func cleanTicker(_ ticker: String) {
    subscriptions.removeValue(forKey: ticker)?.cancel()
  }
}

