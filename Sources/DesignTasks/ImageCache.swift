//
//  ImageCache.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 31.12.26.
//
import Foundation

protocol ImageClient: Sendable {
  func download(_ url: URL) async throws -> Data
}
// inspired by Apple WWDC https://developer.apple.com/videos/play/wwdc2021/10133/?time=719
actor ImageCache {
  enum State {
    case downloading(task: Task<Data, Error>)
    case cached(data: Data)
  }
  private var cache: [URL: State] = [:]
  private let client: any ImageClient


  init(client: any ImageClient) {
    self.client = client
  }

  func image(for url: URL) async throws -> Data {
    if let state = cache[url] {
      switch state {
      case .downloading(let task):
        return try await task.value
      case .cached(let data):
        return data
      }
    }

    let task = Task {
      return try await client.download(url)
    }
    cache[url] = .downloading(task: task)
    do {
      let data = try await task.value
      cache[url] = .cached(data: data)
      return data
    } catch {
      cache.removeValue(forKey: url)
      throw error
    }
  }
}
