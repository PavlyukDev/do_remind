import SwiftUI

@main struct MyApp: App {
  private let repository: AlertRepository = MockAlertRepository()

  var body: some Scene {
    WindowGroup {
      AlertsScreen()
        .environment(\.alertRepository, repository)
    }
  }
}

extension EnvironmentValues {
  @Entry var alertRepository: AlertRepository = MockAlertRepository()
}
