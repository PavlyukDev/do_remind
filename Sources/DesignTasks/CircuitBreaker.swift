//
//  CircuitBreaker.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 21.12.26.
//

/*
## Problem
 Your application communicates with multiple remote services. Sometimes these services become unavailable, and repeatedly sending requests to a failing service wastes resources.

 Implement a CircuitBreaker that temporarily blocks requests to services experiencing repeated failures.

 ## Requirements
 - Each service is identified by a unique String.
 - If a service fails 3 times within the last 60 seconds, block subsequent requests to that service.
 - After 30 seconds of being blocked, allow requests again.
 - Failures and blocking periods are tracked independently for each service.
 - Blocked requests must fail immediately without calling the remote service.
 - Successful requests return the original response.
*/

import Foundation

protocol RemoteService: Sendable {
  func execute(serviceID: String) async throws -> String
}

enum CircuitBreakerError: Error {
  case circuitOpen
}

actor CircuitBreaker {

  private struct ServiceState {
    var failures: [TimeInterval] = []
    var blockedUntil: TimeInterval?
    var generation = 0
  }

  private let remoteService: any RemoteService
  private let failureThreshold: Int
  private let failureWindow: TimeInterval
  private let cooldown: TimeInterval

  private var services: [String: ServiceState] = [:]

  init(
    remoteService: any RemoteService,
    failureThreshold: Int = 3,
    failureWindow: TimeInterval = 60,
    cooldown: TimeInterval = 30
  ) {
    self.remoteService = remoteService
    self.failureThreshold = failureThreshold
    self.failureWindow = failureWindow
    self.cooldown = cooldown
  }


  private func prepareRequest(_ serviceID: String) throws -> Int {
    guard let state = services[serviceID] else { return 0 }

    if let blockedUntil = state.blockedUntil,
        Date().timeIntervalSince1970 < blockedUntil  {
      throw CircuitBreakerError.circuitOpen
    }

    services[serviceID]?.blockedUntil = nil
    return state.generation
  }

  private func recordFailure(for serviceID: String, generation: Int) {
    var state = services[serviceID, default: ServiceState()]

    guard generation == state.generation else { return }

    let now = Date().timeIntervalSince1970
    state.failures.removeAll { now - $0 > failureWindow }
    state.failures.append(now)

    if state.failures.count >= failureThreshold {
      state.blockedUntil = now + cooldown
      state.generation += 1
      state.failures = []
    }
    services[serviceID] = state
  }

  func execute(serviceID: String) async throws -> String {
    let generation = try prepareRequest(serviceID)
    do {
      return try await remoteService.execute(serviceID: serviceID)
    } catch {
      recordFailure(for: serviceID, generation: generation)
      throw error
    }
  }
}
