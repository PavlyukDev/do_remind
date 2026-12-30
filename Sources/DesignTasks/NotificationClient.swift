//
//  NotificationClient.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 30.12.26.
//
import Foundation

nonisolated
// The lock protects both dictionaries. Callbacks run synchronously after unlocking.
public final class NotificationClient: @unchecked Sendable {
  public struct Notification {
    let name: String
    let object: Any
  }
  public typealias Subscriber = @Sendable (Notification) throws -> Void
  private let lock: NSLock = .init()
  private var subscribers: [UUID: (String, Subscriber)] = [:]
  private var notifications: [String: Set<UUID>] = [:]

  private init() {}
  public static let current = NotificationClient()

  public func subscribe(name: String, _ event: @escaping Subscriber) -> UUID {
    let uuid = UUID()
    lock.withLock {
      subscribers[uuid] = (name, event)
      notifications[name, default: []].insert(uuid)
    }
    return uuid
  }

  public func unsubscribe(_ id: UUID) {
    defer {
      lock.unlock()
    }
    lock.lock()
    guard let (noticationName, _) = subscribers.removeValue(forKey: id),
          var subscribers = notifications[noticationName] else { return }
    subscribers.remove(id)
    if subscribers.isEmpty {
      notifications.removeValue(forKey: noticationName)
    } else {
      notifications[noticationName] = subscribers
    }
  }

  public func post(notification: Notification) {
    lock.lock()
    guard let ids = notifications[notification.name] else {
      lock.unlock()
      return
    }
    let subscribers = subscribers
    lock.unlock()
    for id in ids {
      try? subscribers[id]?.1(notification)
    }
  }

  public func removeAllSubscriptions() {
    lock.lock()
    notifications.removeAll()
    subscribers.removeAll()
    lock.unlock()
  }
}
