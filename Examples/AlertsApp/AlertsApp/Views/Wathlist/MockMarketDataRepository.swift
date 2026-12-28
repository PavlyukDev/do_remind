import Foundation

struct MockMarketDataRepository: MarketDataRepository {
    private let tickers = [
        Ticker(name: "AAPL", company: "Apple", price: 225),
        Ticker(name: "MSFT", company: "Microsoft", price: 420),
        Ticker(name: "GOOGL", company: "Alphabet", price: 175),
        Ticker(name: "AMZN", company: "Amazon", price: 205)
    ]

    func getTickers() async throws -> [Ticker] {
        tickers
    }

    func events() -> AsyncStream<MarketEvent> {
        AsyncStream(bufferingPolicy: .bufferingNewest(tickers.count + 1)) { continuation in
            continuation.yield(.connection(.connected))

            let task = Task {
                defer { continuation.finish() }

                while !Task.isCancelled {
                    try await Task.sleep(for: .seconds(1))

                    for ticker in tickers {
                        // Measure change from the initial price returned by getTickers().
                        let change = Decimal(Int.random(in: -200...200)) / 100
                        let percent = change * 100 / ticker.price
                        let quote = QuoteUpdate(
                            symbol: ticker.name,
                            price: ticker.price + change,
                            percentageChange: NSDecimalNumber(decimal: percent).doubleValue
                        )
                        continuation.yield(.quote(quote))
                    }
                }
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }
}
