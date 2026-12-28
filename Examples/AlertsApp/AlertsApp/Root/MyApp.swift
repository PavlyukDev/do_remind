import SwiftUI

@main struct MyApp: App {
  private let repository: AlertRepository = MockAlertRepository()
  private let markedData: MarketDataRepository = MockMarketDataRepository()

  var body: some Scene {
    WindowGroup {
      AlertsScreen()
        .environment(\.alertRepository, repository)
        .environment(\.marketDataRepository, markedData)
    }
  }
}

extension EnvironmentValues {
  @Entry var alertRepository: AlertRepository = MockAlertRepository()
  @Entry var marketDataRepository: MarketDataRepository = MockMarketDataRepository()
}
