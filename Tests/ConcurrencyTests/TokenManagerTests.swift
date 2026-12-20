//
//  TokenManagerTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 20.12.26.
//

import Testing
import Foundation
@testable import Concurrency

actor AuthAPIMock: AuthAPI {
  var refreshTokenCount: Int = 0
  var refreshTokenArgs: [String] = []
  var _refreshToken: Concurrency.AuthToken?
  var refreshTokenReturn: Concurrency.AuthToken {
    return _refreshToken ?? AuthToken(
      accessToken: UUID().uuidString,
      refreshToken: UUID().uuidString,
      expiresAt: Date.distantFuture
    )
  }
  var suspendRequests: Bool = false
  private var waiters: [CheckedContinuation<Concurrency.AuthToken, Never>] = []

  init(refreshTokenReturn: Concurrency.AuthToken? = nil) {
    self._refreshToken = refreshTokenReturn
  }

  func refreshToken(_ refreshToken: String) async throws -> Concurrency.AuthToken {
    refreshTokenCount += 1
    refreshTokenArgs.append(refreshToken)

    return await withCheckedContinuation { continuation in
      if suspendRequests {
        waiters.append(continuation)
      } else {
        continuation.resume(returning: refreshTokenReturn)
      }
    }
  }

  func setSuspendRequests(_ suspend: Bool) {
    suspendRequests = suspend
  }

  func passRefreshTokens() {
    suspendRequests = false
    while let waiter = waiters.popLast() {
      waiter.resume(returning: refreshTokenReturn)
    }
  }
}

@Suite
struct ConcurrencyTets {
  let mock = AuthAPIMock(refreshTokenReturn: AuthToken(
    accessToken: "new-access-token",
    refreshToken: "new-refresh-token",
    expiresAt: Date.distantFuture
  ))
  lazy var manager: TokenManager = {
    TokenManagerCancelableImpl(api: mock)
  }()

  @Test
  func testMultipleRefreshTokenRequests() async throws {
    let manager = TokenManagerCancelableImpl(
      api: mock,
      authToken:
        AuthToken(
          accessToken: "1",
          refreshToken: "2",
          expiresAt: Date.distantPast
        )
    )
    let results = try await withThrowingTaskGroup(of: String.self) { group in
      for _ in 0..<100 {
        group.addTask {
          try await manager.validAccessToken()
        }
      }

      var tokens: Set<String> = []
      for try await token in group {
        tokens.insert(token)
      }
      return tokens
    }
    #expect(await mock.refreshTokenCount == 1)
    #expect(await mock.refreshTokenArgs == ["2"])
    #expect(results == Set(["new-access-token"]))
  }

  @Test
  func testMultipleRefreshTokenWithPauseRequests() async throws {
    let mock = self.mock

    await mock.setSuspendRequests(true)
    let manager = TokenManagerCancelableImpl(
      api: mock,
      authToken:
        AuthToken(
          accessToken: "1",
          refreshToken: "2",
          expiresAt: Date.distantPast
        )
    )
    let requestCount = 100
    let results = try await withThrowingTaskGroup(of: String.self) { group in
      for _ in 0..<requestCount {
        group.addTask {
          try await manager.validAccessToken()
        }
      }

      // Both actors must be ready before the mock releases the refresh.
      let clock = ContinuousClock()
      let deadline = clock.now + .seconds(2)
      while clock.now < deadline {
        if await manager.pendingRequestCount == requestCount,
           await mock.refreshTokenCount > 0 {
          break
        }
        try await Task.sleep(for: .milliseconds(5))
      }

      #expect(await manager.pendingRequestCount == requestCount)
      #expect(await mock.refreshTokenCount == 1)
      await mock.passRefreshTokens()

      var tokens: [String] = []
      for try await token in group {
        tokens.append(token)
      }
      return tokens
    }
    #expect(await mock.refreshTokenCount == 1)
    #expect(await mock.refreshTokenArgs == ["2"])
    #expect(results.count == requestCount)
    #expect(Set(results) == ["new-access-token"])
  }
}
