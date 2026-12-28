//
//  WatchlistView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 28.12.26.
//

import SwiftUI

struct WatchlistView: View {
  @State
  private var viewModel: WatchlistViewModel

  init(repository: any MarketDataRepository) {
    _viewModel = .init(initialValue: WatchlistViewModel(repository: repository, throttleDuration: .seconds(5)))
  }

  private var statusColor: Color {
    switch viewModel.connectionState {
    case .connecting: .secondary
    case .connected: .green
    case .disconnected: .red
    }
  }

  var body: some View {
    VStack(spacing: 0) {
      HStack {
        Text("Watchlist")
          .font(.title.bold())
          .accessibilityAddTraits(.isHeader)
        Spacer()
        Label(viewModel.connectionState.localizeDescription,
              systemImage: viewModel.connectionState == .disconnected ? "wifi.slash" : "wifi")
          .font(.caption)
          .foregroundStyle(statusColor)
          .padding(.horizontal, 8)
          .padding(.vertical, 3)
          .background(statusColor.opacity(0.12), in: .capsule)
      }
      .padding()

      Divider()
        .padding(.horizontal)

      List(viewModel.tickers, id: \.name) { ticker in
        TickerRow(ticker: ticker)
      }
      .listStyle(.plain)
    }
    .task {
      await viewModel.startMonitoring()
    }
  }
}

#Preview {
  WatchlistView(repository: MockMarketDataRepository())
}
