import SwiftUI

@main struct MyApp: App {
  private let repository: AlertRepository = MockAlertRepository()
  var body: some Scene {
    WindowGroup {
      AlertsView(
        viewModel:
          AlertsViewModel(
            repository: repository
          )
      )
    }
  }
}
