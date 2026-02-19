import SwiftUI
import ShopCore

struct PriceView: View {
    let amount: Decimal
    let font: Font
    let color: Color

    init(amount: Decimal, font: Font = .body, color: Color = .primary) {
        self.amount = amount
        self.font = font
        self.color = color
    }

    var body: some View {
        Text(MoneyFormatter.string(from: amount))
            .font(font)
            .foregroundStyle(color)
            .accessibilityLabel("Price \(MoneyFormatter.string(from: amount))")
    }
}
