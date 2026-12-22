//
//  TokenManagerTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 20.12.26.
//

import Combine
import Testing
import Foundation
@testable import design

actor AuthAPIMock: AuthAPI {
  var refreshTokenCount: Int = 0
  var refreshTokenArgs: [String] = []
  var _refreshToken: design.AuthToken?
  var refreshTokenReturn: design.AuthToken {
    return _refreshToken ?? AuthToken(
      accessToken: UUID().uuidString,
      refreshToken: UUID().uuidString,
      expiresAt: Date.distantFuture
    )
  }
  var suspendRequests: Bool = false
  private var waiters: [CheckedContinuation<design.AuthToken, Never>] = []

  init(refreshTokenReturn: design.AuthToken? = nil) {
    self._refreshToken = refreshTokenReturn
  }

  func refreshToken(_ refreshToken: String) async throws -> design.AuthToken {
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
    let token = AuthToken(accessToken: "1", refreshToken: "2", expiresAt: .distantPast)
    let manager = TokenManagerCancelableImpl(api: mock, authToken: token)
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
    #expect(try await manager.validAccessToken() == "new-access-token")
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

private struct CallbackAPI: AuthAPIGCD {
  let mock: AuthAPIMock

  func refreshToken(_ token: String, completion: @escaping @Sendable (Result<design.AuthToken, Error>) -> Void) {
    Task {
      do {
        completion(.success(try await mock.refreshToken(token)))
      } catch {
        completion(.failure(error))
      }
    }
  }
}

@Test
func gcdSharesRefresh() async throws {
  let mock = AuthAPIMock()
  let manager = TokenManagerGCDImpl(api: CallbackAPI(mock: mock), authToken:
                                      AuthToken(accessToken: "old", refreshToken: "refresh", expiresAt: .distantPast))
  try await withThrowingTaskGroup(of: String.self) { group in
    for _ in 0..<100 {
      group.addTask {
        try await withCheckedThrowingContinuation { continuation in
          manager.validAccessToken { continuation.resume(with: $0) }
        }
      }
    }
    var values = Set<String>()
    for try await value in group { values.insert(value) }
    #expect(values.count == 1)
  }
  #expect(await mock.refreshTokenArgs == ["refresh"])
}

private final class PublisherAPI: AuthAPICombine, @unchecked Sendable {
  // The test drives subscriptions and resolves the promise on one thread.
  var arguments: [String] = []
  var resolve: Future<design.AuthToken, Error>.Promise?

  func refreshToken(_ token: String) -> Future<design.AuthToken, Error> {
    arguments.append(token)
    return Future { self.resolve = $0 }
  }
}

@Test
func combineSharesRefreshAndCachesToken() {
  let api = PublisherAPI()
  let manager = TokenManagerCombineImpl(api: api, authToken:
                                          AuthToken(accessToken: "old", refreshToken: "refresh", expiresAt: .distantPast))
  var values: [String] = []
  func subscribe() -> AnyCancellable {
    manager.validAccessToken().sink(receiveCompletion: {
      if case let .failure(error) = $0 { Issue.record(error) }
    }, receiveValue: { values.append($0) })
  }
  let subscriptions = (0..<100).map { _ in subscribe() }
  withExtendedLifetime(subscriptions) {
    #expect(api.arguments == ["refresh"])
    api.resolve?(.success(AuthToken(accessToken: "new", refreshToken: "next", expiresAt: .distantFuture)))
    _ = subscribe()
    #expect(values == Array(repeating: "new", count: 101))
    #expect(api.arguments == ["refresh"])
  }
}
