//
//  AlertsAppTests.swift
//  AlertsAppTests
//
//  Created by Vitalii Pavliuk on 29.12.26.
//

import Testing
import Foundation
@testable import AlertsApp

actor MockMarketDataFeed: MarketDataFeed {
    enum Event: Equatable, Sendable {
        case subscribed(String)
        case unsubscribed(String)
    }

    private let channel = AsyncStream<Event>.makeStream()
    nonisolated var events: AsyncStream<Event> { channel.stream }
    private var continuations: [String: AsyncStream<PriceUpdate>.Continuation] = [:]
    private(set) var subscriptionCount = 0

    func subscribe(to symbol: String) async -> AsyncStream<PriceUpdate> {
        let (stream, continuation) = AsyncStream<PriceUpdate>.makeStream()
        continuations[symbol] = continuation
        subscriptionCount += 1
        channel.continuation.yield(.subscribed(symbol))
        return stream
    }

    func send(_ update: PriceUpdate) {
        continuations[update.ticker]?.yield(update)
    }

    func finish(_ ticker: String) {
        continuations[ticker]?.finish()
    }

    func unsubscribe(from symbol: String) async {
        continuations.removeValue(forKey: symbol)?.finish()
        channel.continuation.yield(.unsubscribed(symbol))
    }
}

@Suite(.timeLimit(.minutes(1)))
struct AlertsAppTests {
    private let feed = MockMarketDataFeed()
    private let apple = PriceUpdate(ticker: "AAPL", oldPrice: 31, currentPrice: 12)
    private let rebound = PriceUpdate(ticker: "AAPL", oldPrice: 12, currentPrice: 31)
    private let microsoft = PriceUpdate(ticker: "MSFT", oldPrice: 10, currentPrice: 11)

    // The service starts its upstream subscription in a separate task.
    private func expectEvent(_ expected: MockMarketDataFeed.Event) async {
        var events = feed.events.makeAsyncIterator()
        let event = await events.next()
        #expect(event == expected)
    }

    private func expectNext(
        _ iterator: inout AsyncStream<PriceUpdate>.Iterator,
        _ expected: PriceUpdate,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async throws {
        let next = await iterator.next()
        let update = try #require(next, sourceLocation: sourceLocation)
        #expect(update.ticker == expected.ticker, sourceLocation: sourceLocation)
        #expect(update.oldPrice == expected.oldPrice, sourceLocation: sourceLocation)
        #expect(update.currentPrice == expected.currentPrice, sourceLocation: sourceLocation)
    }

    @Test func testSubscriptionWorks() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        var iterator = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        await feed.send(apple)
        try await expectNext(&iterator, apple)
    }

    @Test func preservesOrderAndDuplicateUpdates() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        var iterator = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        let updates = [apple, apple, rebound]
        for update in updates {
            await feed.send(update)
        }
        for update in updates {
            try await expectNext(&iterator, update)
        }
    }

    @Test func concurrentSubscribersShareOneFeed() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        async let first = service.subscribe(ticker: "AAPL")
        async let second = service.subscribe(ticker: "AAPL")
        var a = await first.makeAsyncIterator()
        var b = await second.makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        await feed.send(apple)
        try await expectNext(&a, apple)
        try await expectNext(&b, apple)
        #expect(await feed.subscriptionCount == 1)
    }

    @Test func keepsTickersSeparate() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        var a = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        var b = await service.subscribe(ticker: "MSFT").makeAsyncIterator()
        await expectEvent(.subscribed("MSFT"))

        await feed.send(apple)
        try await expectNext(&a, apple)
        await feed.send(microsoft)
        try await expectNext(&b, microsoft)
        await feed.send(rebound)
        try await expectNext(&a, rebound)
    }

    @Test func lateSubscriberOnlyReceivesNewUpdates() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        var first = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        await feed.send(apple)
        try await expectNext(&first, apple)

        var late = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await feed.send(rebound)
        try await expectNext(&late, rebound)
        try await expectNext(&first, rebound)
    }

    @Test func cancellingOneSubscriberKeepsTheOtherConnected() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        let stream = await service.subscribe(ticker: "AAPL")
        let consumer = Task {
            for await _ in stream {}
        }
        var remaining = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        consumer.cancel()
        await consumer.value

        await feed.send(apple)
        try await expectNext(&remaining, apple)
        #expect(await feed.subscriptionCount == 1)
    }

    @Test func lastCancellationDisconnectsAndAllowsResubscription() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        let stream = await service.subscribe(ticker: "AAPL")
        let consumer = Task {
            for await _ in stream {}
        }
        await expectEvent(.subscribed("AAPL"))
        consumer.cancel()
        await consumer.value
        await expectEvent(.unsubscribed("AAPL"))

        var next = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        await feed.send(rebound)
        try await expectNext(&next, rebound)
    }

    @Test func reconnectsAfterUnexpectedFeedCompletion() async throws {
        let service = MarketDataFeedRepository(marketDataFeed: feed)
        var iterator = await service.subscribe(ticker: "AAPL").makeAsyncIterator()
        await expectEvent(.subscribed("AAPL"))
        await feed.send(apple)
        try await expectNext(&iterator, apple)

        await feed.finish("AAPL")
        await expectEvent(.unsubscribed("AAPL"))
        await expectEvent(.subscribed("AAPL"))
        await feed.send(rebound)
        try await expectNext(&iterator, rebound)
    }
}
