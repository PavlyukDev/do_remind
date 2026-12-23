import SwiftUI


enum Currency: String {
  case eur = "EUR"
  case usd = "USD"
}
struct Ticker {
  let name: String
  let price: Decimal
  let currency: Currency
  let isEnabled: Bool

  var formatedPrice: String {
    return price.formatted(.currency(code: currency.rawValue))
  }
}

struct AlertView: View {
  @Binding var state: Ticker

  var body: some View {
    HStack {
      Text(state.name)
        .font(.headline)
      Text(state.formatedPrice)
        .font(.headline)
      Label(
        state.isEnabled ? "Enabled" : "Disabled",
        systemImage: state.isEnabled
        ? "checkmark.circle.fill"
        : "xmark.circle"
      )
      .foregroundStyle(state.isEnabled ? Color.green : Color.secondary)
    }.padding()
  }
}



#Preview("Price alert") {
  AlertView(
    state:  .constant(
      Ticker(
        name: "APPL",
        price: 250.21,
        currency: .eur,
        isEnabled: true
      )
    )
  )
  AlertView(
    state: .constant(
      Ticker(
        name: "GOOGL",
        price: 120.21,
        currency: .usd,
        isEnabled: false
      )
    )
  )
}
