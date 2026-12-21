import Foundation
import Testing
@testable import design

struct CurrencyConverterTests {
    private enum APIError: Error {
        case unavailable
    }

    private actor RateAPI: ExchangeRateAPI {
        private(set) var calls = 0

        func fetchRate(from: Currency, to: Currency) async throws -> Decimal {
            calls += 1
            switch (from, to) {
            case (.EUR, .USD): return calls == 1 ? 1.25 : 1.5
            case (.USD, .EUR): return 0.8
            default: throw APIError.unavailable
            }
        }
    }

    @Test func identicalCurrenciesSkipAPI() async throws {
        let api = RateAPI()
        let converter = CurrencyConverter(api: api)

        let result = try await converter.convert(amount: 12.5, from: .EUR, to: .EUR)

        #expect(result == 12.5)
        #expect(await api.calls == 0)
    }

    @Test func freshRateIsReusedForDifferentAmounts() async throws {
        let api = RateAPI()
        let converter = CurrencyConverter(api: api)

        let first = try await converter.convert(amount: 10, from: .EUR, to: .USD)
        let second = try await converter.convert(amount: 20, from: .EUR, to: .USD)

        #expect(first == 12.5)
        #expect(second == 25)
        #expect(await api.calls == 1)
    }

    @Test func expiredRateIsRefreshed() async throws {
        let api = RateAPI()
        let converter = CurrencyConverter(api: api, ttl: 0)

        let first = try await converter.convert(amount: 10, from: .EUR, to: .USD)
        let second = try await converter.convert(amount: 10, from: .EUR, to: .USD)

        #expect(first == 12.5)
        #expect(second == 15)
        #expect(await api.calls == 2)
    }

    @Test func oppositeDirectionsAreCachedIndependently() async throws {
        let api = RateAPI()
        let converter = CurrencyConverter(api: api)

        for _ in 0..<2 {
            let dollars = try await converter.convert(amount: 8, from: .EUR, to: .USD)
            let euros = try await converter.convert(amount: 10, from: .USD, to: .EUR)
            #expect(dollars == 10)
            #expect(euros == 8)
        }
        #expect(await api.calls == 2)
    }

    @Test func propagatesAPIError() async {
        let converter = CurrencyConverter(api: RateAPI())

        await #expect(throws: APIError.unavailable) {
            try await converter.convert(amount: 10, from: .GBP, to: .CHF)
        }
    }

    @Test func concurrentConversionsForSamePairShareOneRequest() async throws {
        actor SlowAPI: ExchangeRateAPI {
            private(set) var calls = 0

            func fetchRate(from: Currency, to: Currency) async throws -> Decimal {
                calls += 1
                try await Task.sleep(for: .milliseconds(100))
                return 1.25
            }
        }

        let api = SlowAPI()
        // Disable cache reuse so only overlapping requests can share a rate.
        let converter = CurrencyConverter(api: api, ttl: 0)

        async let first = converter.convert(amount: 8, from: .EUR, to: .USD)
        async let second = converter.convert(amount: 16, from: .EUR, to: .USD)
        async let third = converter.convert(amount: 24, from: .EUR, to: .USD)
        let amounts = try await [first, second, third]

        #expect(amounts == [10, 20, 30])
        #expect(await api.calls == 1)
    }

    @Test func concurrentConversionsReturnCorrectAmounts() async throws {
        let converter = CurrencyConverter(api: RateAPI())

        async let first = converter.convert(amount: 10, from: .USD, to: .EUR)
        async let second = converter.convert(amount: 20, from: .USD, to: .EUR)
        let results = try await (first, second)

        #expect(results.0 == 8)
        #expect(results.1 == 16)
    }
}
