import Foundation

public struct CartItem: Identifiable, Equatable {
    public var id: String { variant.id }

    public let variant: ProductVariant
    public let productTitle: String
    public let quantity: Int

    public init(variant: ProductVariant, productTitle: String, quantity: Int) {
        self.variant = variant
        self.productTitle = productTitle
        self.quantity = quantity
    }

    public var lineTotal: Decimal {
        variant.price * Decimal(quantity)
    }
}

public struct CartSummary: Equatable {
    public let subtotal: Decimal
    public let total: Decimal
    public let itemCount: Int

    public init(subtotal: Decimal, total: Decimal, itemCount: Int) {
        self.subtotal = subtotal
        self.total = total
        self.itemCount = itemCount
    }
}
