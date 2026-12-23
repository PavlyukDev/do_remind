import Foundation

struct MockError: LocalizedError {
  let message: String

  var errorDescription: String? { message }
}

actor MockAlertRepository: AlertRepository {
  private let result: Result<[Alert], Error>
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
