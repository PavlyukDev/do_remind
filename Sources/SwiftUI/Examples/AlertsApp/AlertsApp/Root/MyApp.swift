import SwiftUI

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
          AlertsView(
            viewModel:
              AlertsViewModel(
                repository: MockAlertRepository()
              )
          )
        }
    }
}
