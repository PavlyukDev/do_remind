import Foundation

actor MockProductService: ProductService {
    private var delays: ArraySlice<Duration>
    private let products = [
        Product(id: "1", name: "iPhone"),
        Product(id: "2", name: "iPad"),
        Product(id: "3", name: "MacBook Air"),
        Product(id: "4", name: "AirPods")
    ]

    /// Delays apply in arrival order. Later searches return immediately.
    init(delays: [Duration] = []) {
        self.delays = delays[...]
    }

    func search(_ query: String) async throws -> [Product] {
        if let delay = delays.popFirst() {
            try await Task.sleep(for: delay)
        }

        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return [] }

        return products.filter { $0.name.localizedCaseInsensitiveContains(term) }
    }
}
