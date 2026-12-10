//
//  Created by Vitalii Pavliuk on 10.12.26.
//

import Foundation

struct AsyncWriterIterator: AsyncIteratorProtocol {
  let text: String
  private var index: String.Index

  init(_ text: String) {
    self.text = text
    self.index = text.startIndex
  }

  mutating func next() async throws -> String? {
    guard index < text.endIndex else { return nil }

    try await Task.sleep(nanoseconds: 1_000_000_000)

    let result = text[text.startIndex...index]
    index = text.index(after: index)
    return String(result)
  }
}

struct AsyncWriter: AsyncSequence {
  let text: String

  func makeAsyncIterator() -> AsyncWriterIterator {
    return AsyncWriterIterator(text)
  }
}

func testAsyncWriter() async throws {
  for try await item in AsyncWriter(text: "This text is appearing slowly...") {
    print(item)
  }
}
