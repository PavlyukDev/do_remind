import Foundation

struct MockError: LocalizedError {
  let message: String

  var errorDescription: String? { message }
}

actor MockAlertRepository: AlertRepository {
  private var result: Result<[Alert], Error>
  private var continuation: AsyncStream<PriceUpdate>.Continuation?
  let loadingTime: Int

  init(alerts: [Alert] = MockAlertRepository.sampleAlerts, loadingTime: Int = 0) {
    result = .success(alerts)
    self.loadingTime = loadingTime
  }

  init(error: Error, loadingTime: Int = 0) {
    result = .failure(error)
    self.loadingTime = loadingTime
  }

  func getAlerts() async throws -> [Alert] {
    try await Task.sleep(for: .seconds(loadingTime))
    return try result.get()
  }

  func saveAlert(_ alert: Alert) async throws -> Alert {
    try await Task.sleep(for: .seconds(1))
    switch result {
    case .success(let alerts):
      var savedAlert = alert
      savedAlert.status = .active
      result = .success(alerts + [savedAlert])
      return savedAlert
    case .failure(let error):
      throw error
    }
  }

  func updateAlert(_ alert: Alert) async throws {
    try await Task.sleep(for: .seconds(1))
    switch result {
    case .success(var alerts):
      if let index = alerts.firstIndex(where: { $0.id == alert.id }) {
        alerts[index] = alert
        result = .success(alerts)
      } else {
        throw MockError(message: "Can't find an alert")
      }
    case .failure(let error):
      throw error
    }
  }

  func deleteAlert(_ alert: Alert) async throws {
    try await Task.sleep(for: .seconds(1))
    switch result {
    case .success(var alerts):
      if let index = alerts.firstIndex(where: { $0.id == alert.id }) {
        alerts.remove(at: index)
        result = .success(alerts)
      } else {
        throw MockError(message: "Can't find an alert")
      }
    case .failure(let error):
      throw error
    }
  }

  func stop() {
    continuation?.finish()
    continuation = nil
  }

  func startMonitoring() async -> AsyncStream<PriceUpdate> {
    stop()
    return AsyncStream { continuation in
      self.continuation = continuation
      let producer = Task {
          while true {
            try await Task.sleep(for: .seconds(3))

            guard let randomPrice = await MockAlertRepository.prices.randomElement() else { continue }
            let current = NSDecimalNumber(decimal: randomPrice.currentPrice).doubleValue
            let old = NSDecimalNumber(decimal: randomPrice.oldPrice).doubleValue
            let new = Double.random(in: min(current, old)...max(current, old))

            let priceUpdate = PriceUpdate(
              ticker: randomPrice.ticker,
              oldPrice: randomPrice.currentPrice,
              currentPrice: Decimal(new)
            )
            continuation.yield(priceUpdate)
          }
      }
      continuation.onTermination = { _ in
        producer.cancel()
      }
    }
  }

  private static let prices: [PriceUpdate] = [
    PriceUpdate(ticker: "AAPL", oldPrice: 230.21, currentPrice: 250.32),
    PriceUpdate(ticker: "MSFT", oldPrice: 435.6, currentPrice: 458.2),
    PriceUpdate(ticker: "NVDA", oldPrice: 145.32, currentPrice: 156.32),
  ]

  private nonisolated static let sampleAlerts = [
    Alert(
      id: UUID(),
      ticker: "AAPL",
      companyName: "Apple",
      price: 200,
      currency: .usd,
      type: .above,
      status: .active
    ),
    Alert(
      id: UUID(),
      ticker: "MSFT",
      companyName: "Microsoft",
      price: 420,
      currency: .usd,
      type: .below,
      status: .active
    ),
    Alert(
      id: UUID(),
      ticker: "NVDA",
      companyName: "NVIDIA",
      price: 150,
      currency: .usd,
      type: .above,
      status: .active
    ),
    Alert(
      id: UUID(),
      ticker: "AAPL",
      companyName: "Apple",
      price: 250,
      currency: .usd,
      type: .above,
      status: .active
    ),
    Alert(
      id: UUID(),
      ticker: "SIE",
      companyName: "Siemens",
      price: 180,
      currency: .eur,
      type: .below,
      status: .triggered
    )
  ]
}
