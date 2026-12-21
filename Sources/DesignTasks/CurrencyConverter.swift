//
//  CurrencyConverter.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 21.12.26.
//
/*
 Problem
 Implement a currency conversion service that retrieves exchange rates from an external API and converts monetary amounts between currencies.

 To reduce external API traffic and latency, the service should cache exchange rates.
 Requirements
 - Exchange rates are cached for 60 seconds.
 - Expired rates must be refreshed before conversion.
 - Currency pairs are cached independently.
 - If the requested currencies are identical, return the original amount without calling the API.
 - If the external API fails, propagate the error.
 - Support concurrent requests safely.
 */
import Foundation

enum Currency: String, Hashable, Sendable {
  case EUR, USD, GBP, CAD, CHF
}

protocol ExchangeRateAPI: Sendable {
  func fetchRate(
    from: Currency,
    to: Currency
  ) async throws -> Decimal
}

actor CurrencyConverter {
  private struct ExchangeRateKey: Hashable {
    let from: Currency
    let to: Currency

    init(_ from: Currency, _ to: Currency) {
      self.from = from
      self.to = to
    }
  }
  private struct ExchangeRate {
    let rate: Decimal
    let refreshDate: TimeInterval
  }

  private let api: ExchangeRateAPI
  private let ttl: TimeInterval
  private var cache: [ExchangeRateKey: ExchangeRate] = [:]
  private var requestsInProgress: [ExchangeRateKey: Task<Decimal, Error>] = [:]

  init(api: any ExchangeRateAPI, ttl: TimeInterval = 60) {
    self.api = api
    self.ttl = ttl
  }

  private func rate(for key: ExchangeRateKey) async throws -> Decimal {
    if key.from == key.to {
      return 1
    }
    if let cachedRate = cache[key],
        Date().timeIntervalSince1970 - cachedRate.refreshDate < ttl {
      return cachedRate.rate
    } else if let request = requestsInProgress[key] {
      return try await request.value
    } else {
      let request = Task {
        defer { requestsInProgress.removeValue(forKey: key) }
        let rate = try await api.fetchRate(from: key.from, to: key.to)
        cache[key] = ExchangeRate(rate: rate, refreshDate: Date().timeIntervalSince1970)
        return rate
      }
      requestsInProgress[key] = request
      return try await request.value
    }
  }

  func convert(
    amount: Decimal,
    from: Currency,
    to: Currency
  ) async throws -> Decimal {
    let key = ExchangeRateKey(from, to)
    let rate = try await rate(for: key)
    return amount * rate
  }
}
