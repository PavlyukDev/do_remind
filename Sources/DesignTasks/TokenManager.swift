//
//  TokenManager.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 20.12.26.
//

import Combine
import Foundation

protocol AuthAPI: Sendable {
  func refreshToken(_ refreshToken: String) async throws -> AuthToken
}
struct AuthToken: Sendable {
  let accessToken: String
  let refreshToken: String
  let expiresAt: Date
}

extension AuthToken: Codable {}


protocol TokenManager: Sendable {
  func validAccessToken() async throws -> String
}

enum AuthError: Error {
  case refreshTokenHasExpired
  case noRereshToken
  case cannotRefreshToken(code: Int?)
  case userLoggedOut
}

actor TokenManagerImpl: TokenManager {
  private enum Const {
    static let refreshUrl = "https://test.com/refresh"
  }

  private var authToken: AuthToken?
  private let session: URLSession
  private var refreshTask: Task<String, Error>?

  init(session: URLSession = URLSession.shared) {
    // read the token from Keychain
    self.session = session
  }

  func validAccessToken() async throws -> String {
    guard let authToken else {
      throw AuthError.noRereshToken
    }

    if authToken.expiresAt > Date() {
      return authToken.accessToken
    } else {
      return try await refreshToken(with: authToken.refreshToken)
    }
  }

  private func refreshToken(with refreshToken: String) async throws -> String {
    if let refreshTask {
      return try await refreshTask.value
    }

    defer {
      refreshTask = nil
    }
    let refreshTask = Task {
      let request = URLRequest(url: URL(string: "\(Const.refreshUrl)?refresh_token=\(refreshToken)")!)
      let (data, response) = try await session.data(for: request)

      guard (response as? HTTPURLResponse)?.statusCode == 200 else {
        throw AuthError.cannotRefreshToken(code: (response as? HTTPURLResponse)?.statusCode)
      }

      let updatedAuthToken = try JSONDecoder().decode(AuthToken.self, from: data)
      authToken = updatedAuthToken
      return updatedAuthToken.accessToken
    }
    self.refreshTask = refreshTask
    return try await refreshTask.value
  }
}

// The implementation that cancels each task individually
actor TokenManagerCancelableImpl: TokenManager {
  private var authToken: AuthToken?
  private let api: AuthAPI
  private var refreshTask: Task<Void, Never>?
  private var waiters: [UUID: CheckedContinuation<String, Error>] = [:]

  var pendingRequestCount: Int { waiters.count }

  init(api: AuthAPI, authToken: AuthToken? = nil) {
    // read the token from Keychain
    self.authToken = authToken
    self.api = api
  }

  func validAccessToken() async throws -> String {
    try Task.checkCancellation()

    guard let authToken else {
      throw AuthError.noRereshToken
    }

    if authToken.expiresAt > Date() {
      return authToken.accessToken
    } else {
      return try await waitForToken(with: authToken.refreshToken)
    }
  }

  func logout() {
    let waiters = waiters.values

    self.waiters.removeAll()
    refreshTask?.cancel()
    refreshTask = nil
    authToken = nil

    waiters.forEach { $0.resume(throwing: AuthError.userLoggedOut) }
  }

  private func waitForToken(with refreshToken: String) async throws -> String {
    let id = UUID()
    let token: String = try await withTaskCancellationHandler {
      return try await withCheckedThrowingContinuation { continuation in
        guard !Task.isCancelled else {
          continuation.resume(throwing: CancellationError())
          return
        }
        waiters[id] = continuation
        if refreshTask == nil {
          startRefreshToken(with: refreshToken)
        }
      }
    } onCancel: {
      Task {
        await self.cancelWaiter(id)
      }
    }

    try Task.checkCancellation()
    return token
  }

  private func cancelWaiter(_ id: UUID) {
    waiters.removeValue(forKey: id)?.resume(throwing: CancellationError())
  }

  private func completeRefresh(with result: Result<String, Error>) {
    let pending = waiters.values

    waiters.removeAll()
    refreshTask = nil

    for continuation in pending {
      continuation.resume(with: result)
    }
  }

  private func startRefreshToken(with refreshToken: String) {
    guard refreshTask == nil else { return }
    let refreshTask = Task {
      do {
        let updatedAuthToken = try await api.refreshToken(refreshToken)
        guard !Task.isCancelled else { return }
        authToken = updatedAuthToken
        completeRefresh(with: Result.success(updatedAuthToken.accessToken))
      } catch {
        guard !Task.isCancelled else { return }
        completeRefresh(with: Result.failure(error))
      }
    }
    self.refreshTask = refreshTask
  }
}

protocol AuthAPIGCD: Sendable {
  func refreshToken(_ token: String, completion: @escaping @Sendable (Result<AuthToken, Error>) -> Void)
}

protocol TokenManagerGCD: Sendable {
  func validAccessToken(completion: @escaping @Sendable (Result<String, Error>) -> Void)
}

// The serial queue owns all mutable state.
final class TokenManagerGCDImpl: TokenManagerGCD, @unchecked Sendable {
  private let queue = DispatchQueue(label: "TokenManagerGCDImpl")
  private let api: any AuthAPIGCD
  private var authToken: AuthToken?
  private var waiters: [@Sendable (Result<String, Error>) -> Void] = []

  init(api: any AuthAPIGCD, authToken: AuthToken? = nil) {
    self.api = api
    self.authToken = authToken
  }

  func validAccessToken(completion: @escaping @Sendable (Result<String, Error>) -> Void) {
    queue.async { [self] in
      guard let authToken else {
        completion(.failure(AuthError.noRereshToken))
        return
      }
      if authToken.expiresAt > Date() {
        completion(.success(authToken.accessToken))
        return
      }

      waiters.append(completion)
      guard waiters.count == 1 else { return }
      api.refreshToken(authToken.refreshToken) { [self] result in
        queue.async { [self] in
          if case let .success(token) = result {
            self.authToken = token
          }
          let accessToken = result.map(\.accessToken)
          let pending = waiters
          waiters.removeAll()
          pending.forEach { $0(accessToken) }
        }
      }
    }
  }
}

protocol AuthAPICombine: Sendable {
  func refreshToken(_ token: String) -> Future<AuthToken, Error>
}

protocol TokenManagerCombine: Sendable {
  func validAccessToken() -> AnyPublisher<String, Error>
}

// The lock protects the cache and the shared refresh.
final class TokenManagerCombineImpl: TokenManagerCombine, @unchecked Sendable {
  private let lock = NSLock()
  private let api: any AuthAPICombine
  private var authToken: AuthToken?
  private var refresh: Future<AuthToken, Error>?

  init(api: any AuthAPICombine, authToken: AuthToken? = nil) {
    self.api = api
    self.authToken = authToken
  }

  func validAccessToken() -> AnyPublisher<String, Error> {
    Deferred { self.accessTokenPublisher() }.eraseToAnyPublisher()
  }

  private func accessTokenPublisher() -> AnyPublisher<String, Error> {
    lock.withLock {
      guard let authToken else {
        return Fail(error: AuthError.noRereshToken).eraseToAnyPublisher()
      }
      if authToken.expiresAt > Date() {
        return Just(authToken.accessToken).setFailureType(to: Error.self).eraseToAnyPublisher()
      }

      // A Future replays its result to callers that subscribe after completion.
      let request = refresh ?? api.refreshToken(authToken.refreshToken)
      refresh = request
      return request
        .handleEvents(receiveOutput: { token in
          self.finish(request, token: token)
        }, receiveCompletion: { completion in
          if case .failure = completion {
            self.finish(request, token: nil)
          }
        })
        .map(\.accessToken)
        .eraseToAnyPublisher()
    }
  }

  private func finish(_ request: Future<AuthToken, Error>, token: AuthToken?) {
    lock.withLock {
      // A late subscriber must never clear a newer refresh.
      guard refresh === request else { return }
      if let token { authToken = token }
      refresh = nil
    }
  }
}
