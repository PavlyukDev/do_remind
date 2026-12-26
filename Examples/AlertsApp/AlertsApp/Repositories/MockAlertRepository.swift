import Foundation

struct MockError: LocalizedError {
  let message: String

  var errorDescription: String? { message }
}

actor MockAlertRepository: AlertRepository {
  private var result: Result<[Alert], Error>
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
