import Testing
@testable import design

@Suite
struct CircuitBreakerTests {
  private enum ServiceError: Error {
    case unavailable
  }

  private actor ServiceMock: RemoteService {
    private(set) var requests: [String] = []

    func execute(serviceID: String) async throws -> String {
      requests.append(serviceID)
      if serviceID == "payments" {
        throw ServiceError.unavailable
      }
      return "Response from \(serviceID)"
    }
  }

  @Test
  func returnsOriginalResponse() async throws {
    let breaker = CircuitBreaker(remoteService: ServiceMock())

    let response = try await breaker.execute(serviceID: "orders")

    #expect(response == "Response from orders")
  }

  @Test
  func threeFailuresBlockFurtherRequestsWithoutCallingService() async {
    let service = ServiceMock()
    let breaker = CircuitBreaker(remoteService: service)

    for _ in 0..<3 {
      await #expect(throws: ServiceError.unavailable) {
        try await breaker.execute(serviceID: "payments")
      }
    }

    await #expect(throws: CircuitBreakerError.circuitOpen) {
      try await breaker.execute(serviceID: "payments")
    }
    #expect(await service.requests == ["payments", "payments", "payments"])
  }

  @Test
  func blockedServiceDoesNotAffectOtherServices() async throws {
    let breaker = CircuitBreaker(remoteService: ServiceMock(), failureThreshold: 1)

    await #expect(throws: ServiceError.unavailable) {
      try await breaker.execute(serviceID: "payments")
    }
    await #expect(throws: CircuitBreakerError.circuitOpen) {
      try await breaker.execute(serviceID: "payments")
    }

    let response = try await breaker.execute(serviceID: "orders")
    #expect(response == "Response from orders")
  }

  @Test
  func allowsRequestsAfterCooldown() async throws {
    let breaker = CircuitBreaker(remoteService: ServiceMock(), failureThreshold: 1, cooldown: 0.05)

    await #expect(throws: ServiceError.unavailable) {
      try await breaker.execute(serviceID: "payments")
    }
    try await Task.sleep(for: .milliseconds(100))

    await #expect(throws: ServiceError.unavailable) {
      try await breaker.execute(serviceID: "payments")
    }
  }

  @Test
  func expiredFailuresDoNotCountTowardThreshold() async throws {
    let breaker = CircuitBreaker(remoteService: ServiceMock(), failureThreshold: 2, failureWindow: 0.05)

    await #expect(throws: ServiceError.unavailable) {
      try await breaker.execute(serviceID: "payments")
    }
    try await Task.sleep(for: .milliseconds(100))

    for _ in 0..<2 {
      await #expect(throws: ServiceError.unavailable) {
        try await breaker.execute(serviceID: "payments")
      }
    }
  }

  @Test
  func circuitCanOpenAgainAfterCooldown() async throws {
    let service = ServiceMock()
    let breaker = CircuitBreaker(
      remoteService: service,
      failureThreshold: 1,
      cooldown: 0.05
    )

    for attempt in 0..<2 {
      if attempt > 0 {
        try await Task.sleep(for: .milliseconds(100))
      }

      await #expect(throws: ServiceError.unavailable) {
        try await breaker.execute(serviceID: "payments")
      }

      await #expect(throws: CircuitBreakerError.circuitOpen) {
        try await breaker.execute(serviceID: "payments")
      }
    }

    #expect(await service.requests.count == 2)
  }
}
