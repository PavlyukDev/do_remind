//
//  LivePriceListView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 27.12.26.
//

import SwiftUI

struct LivePriceListView: View {
  @State private var viewModel: LivePriceListViewModel

  init(repository: any AlertRepository) {
    _viewModel = .init(initialValue:
                        LivePriceListViewModel(
                          repository: repository
                        )
    )
  }

  var body: some View {
    List {
      ForEach(viewModel.alerts) { alert in
        LivePriceView(
          alert: alert,
          priceUpdate: viewModel.prices[alert.ticker]
        )
      }
    }.task {
      
      await viewModel.startMonitoring()
    }
  }
}

#Preview {
  LivePriceListView(repository: MockAlertRepository())
}
