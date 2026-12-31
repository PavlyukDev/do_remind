//
//  SearchView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 31.12.26.
//
import SwiftUI

struct Product: Identifiable, Sendable {
  let id: String
  let name: String
}

protocol ProductService: Sendable {
  func search(_ query: String) async throws -> [Product]
}

@MainActor
@Observable
final class SearchViewModel {
  var products: [Product] = []
  var isLoading = false
  var error: String?
  private var currentSearchId: UUID?

  private let service: any ProductService

  init(service: any ProductService) {
    self.service = service
  }

  func search(_ query: String) async {
    guard !Task.isCancelled else { return }
    let id = UUID()
    currentSearchId = id
    isLoading = true
    error = nil
    defer {
      if id == currentSearchId {
        isLoading = false
        currentSearchId = nil
      }
    }
    do {
      let products = try await service.search(query)
      guard !Task.isCancelled, currentSearchId == id else { return }
      self.products = products
    } catch {
      guard !Task.isCancelled, currentSearchId == id else { return }
      self.error = error.localizedDescription
    }
  }
}

struct SearchView: View {
  @State private var query = ""
  let viewModel: SearchViewModel

  var body: some View {
    NavigationStack{
      List(viewModel.products) { product in
        Text(product.name)
      }
      .searchable(text: $query, placement: .navigationBarDrawer)
      .task(id: query) {
        await viewModel.search(query)
      }
      .overlay {
        if viewModel.isLoading {
          ProgressView()
        }
      }
    }
  }
}


#Preview("In order") {
  SearchView(
    viewModel:
      SearchViewModel(
        service: MockProductService()
      )
  )
}

#Preview("Out of order") {
  SearchView(
    viewModel:
      SearchViewModel(
        service: MockProductService(delays: [.seconds(2), .milliseconds(100)])
      )
  )
}
