//
//  LivePriceListViewModel.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 27.12.26.
//

import Observation
import Foundation

@Observable
class LivePriceListViewModel {
  private(set) var alerts: [Alert] = []
  private(set) var prices: [String: Decimal] = [:]

  let repository: any AlertRepository

  init(repository: any AlertRepository) {
    self.repository = repository
  }

  func startMonitoring() async {
    do {
      alerts = try await repository.getAlerts()
      let stream = try await repository.startMonitoring()
      for await priceUpdate in stream {
        prices[priceUpdate.ticker] = priceUpdate.currentPrice
      }
    } catch {
      print("Handle error here")
    }
  }
}
