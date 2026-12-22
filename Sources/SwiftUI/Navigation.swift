//
//  Navigation.swift
//  do_remind
//
//  Created by Vitalii Pavliuk on 22.12.26.
//


import SwiftUI

struct DetailView: View {
  let item: String

  init(item: String) {
    self.item = item
    // Watch the Xcode console: this fires 100 times on launch!
    print("⚠️ DetailView initialized for item \(item)")
  }

  var body: some View {
    Text("Detail for Item \(item)")
      .font(.largeTitle)
  }
}

final class Storage {
  var name: String?
}

struct BrokenEagerNavigationView: View {
  let items = Array(1...100)
  private let storage = Storage()

  var body: some View {
    NavigationView {
      List(items, id: \.self) { item in
        // ❌ PROBLEM: DetailView(item:) is initialized immediately
        // for every visible/evaluated row when this screen opens.
        NavigationLink(destination:
                        DetailView(
                          item: storage.name ?? String(item)
                        )
        ) {
          Text("Item \(item)")
        }
      }
      .navigationTitle("Broken (Eager)")
      .toolbar {
        Button {
          storage.name = "A new name"
        } label: {
          Image(systemName: "plus")
        }

      }
    }
  }
}

struct FixedLazyNavigationView: View {
  private let storage = Storage()
  let items = Array(1...100)

  var body: some View {
    NavigationStack {
      List(items, id: \.self) { item in
        // ✅ FIX: Only stores a lightweight Int value. Nothing is built yet.
        NavigationLink("Item \(item)", value: item)
      }
      .navigationTitle("Fixed (Lazy)")
      .toolbar {
        Button {
          storage.name = "A new name"
        } label: {
          Image(systemName: "plus")
        }

      }
      // ✅ This closure runs on the fly ONLY when a row is tapped.
      .navigationDestination(for: Int.self) { item in
        DetailView(
          item: storage.name ?? String(item)
        )
      }
    }
  }
}

#Preview {
  BrokenEagerNavigationView()
  FixedLazyNavigationView()
}
