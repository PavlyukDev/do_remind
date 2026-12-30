//
//  NotificationClientTests.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 30.12.26.
//
import Foundation
import os
import Testing
@testable import design

@Suite(.serialized)
struct NotificationClientTests {

  @Test
  func testNotificationClientSendMessages() async throws  {
    await confirmation("wait for subscribers", expectedCount: 2) { receivedEvent in
      let _ = NotificationClient.current.subscribe(name: "test") { notification in
        let payload = try #require(notification.object as? Int)
        #expect(payload == 1)
        receivedEvent()
      }
      let _ = NotificationClient.current.subscribe(name: "test") { notification in
        let payload = try #require(notification.object as? Int)
        #expect(payload == 1)
        receivedEvent()
      }

      NotificationClient.current.post(notification: NotificationClient.Notification(name: "test", object: 1))
    }
    NotificationClient.current.removeAllSubscriptions()
  }

  @Test
  func testNotificationClientUnsubscribing() async throws  {
    await confirmation("wait for subscribers", expectedCount: 1) { receivedEvent in
      let id = NotificationClient.current.subscribe(name: "test") { notification in
        let payload = try #require(notification.object as? Int)
        #expect(payload == 1)
        receivedEvent()
      }
      NotificationClient.current.post(notification: NotificationClient.Notification(name: "test", object: 1))
      NotificationClient.current.unsubscribe(id)
      NotificationClient.current.post(notification: NotificationClient.Notification(name: "test", object: 1))
    }
    NotificationClient.current.removeAllSubscriptions()
  }

  @Test
  func testNotificationClientUnsubscribingOneSubscriber() async throws  {
    await confirmation("wait for subscribers", expectedCount: 3) { receivedEvent in
      let id = NotificationClient.current.subscribe(name: "test") { notification in
        let payload = try #require(notification.object as? Int)
        #expect(payload == 1)
        receivedEvent()
      }
      let _ = NotificationClient.current.subscribe(name: "test") { notification in
        let payload = try #require(notification.object as? Int)
        #expect(payload == 1)
        receivedEvent()
      }
      NotificationClient.current.post(notification: NotificationClient.Notification(name: "test", object: 1))
      NotificationClient.current.unsubscribe(id)
      NotificationClient.current.post(notification: NotificationClient.Notification(name: "test", object: 1))
    }
    NotificationClient.current.removeAllSubscriptions()
  }

  @Test
  func testPostingUnknownNotification() async {
    let client = NotificationClient.current
    defer { client.removeAllSubscriptions() }

    await confirmation("received known notification") { receivedEvent in
      client.post(notification: .init(name: "unknown", object: 1))
      _ = client.subscribe(name: "test") { _ in receivedEvent() }
      client.post(notification: .init(name: "test", object: 1))
    }
  }

  @Test
  func testUnsubscribingTwice() async {
    let client = NotificationClient.current
    defer { client.removeAllSubscriptions() }

    await confirmation("remaining subscriber received notification") { receivedEvent in
      let id = client.subscribe(name: "test") { _ in Issue.record("Removed subscriber called") }
      _ = client.subscribe(name: "test") { _ in receivedEvent() }
      client.unsubscribe(id)
      client.unsubscribe(id)
      client.post(notification: .init(name: "test", object: 1))
    }
  }

  @Test
  func testSubscriberUnsubscribesItself() async {
    let client = NotificationClient.current
    defer { client.removeAllSubscriptions() }

    await confirmation("subscriber called once") { receivedEvent in
      let subscription = OSAllocatedUnfairLock<UUID?>(initialState: nil)
      let id = client.subscribe(name: "test") { _ in
        receivedEvent()
        let id = try #require(subscription.withLock { $0 })
        client.unsubscribe(id)
      }
      subscription.withLock { $0 = id }

      client.post(notification: .init(name: "test", object: 1))
      client.post(notification: .init(name: "test", object: 2))
    }
  }

  @Test
  func testConcurrentSubscriptionAndPublication() async {
    let client = NotificationClient.current
    defer { client.removeAllSubscriptions() }

    let count = 50
    await confirmation("all subscribers received final post", expectedCount: count) { receivedEvent in
      DispatchQueue.concurrentPerform(iterations: count) { _ in
        _ = client.subscribe(name: "test") { notification in
          if notification.object as? Int == 2 {
            receivedEvent()
          }
        }
        client.post(notification: .init(name: "test", object: 1))
      }
      client.post(notification: .init(name: "test", object: 2))
    }
  }
}
