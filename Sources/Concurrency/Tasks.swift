//
//  Tasks.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 20.12.26.
//

func testTaskValue() async throws {
  let operation = Task {
    print("Operation started")
    try await Task.sleep(for: .seconds(2))
    print("Operation finished")
    return 42
  }

  let first = Task {
    print("First:", try await operation.value)
  }

  let second = Task {
    print("Second:", try await operation.value)
  }

  try await first.value
  try await second.value
}

//Operation started
//Operation finished
//First: 42
//Second: 42
