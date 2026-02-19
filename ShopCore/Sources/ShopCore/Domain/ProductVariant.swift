import Foundation

public struct ProductVariant: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let price: Decimal

    public init(id: String, title: String, price: Decimal) {
        self.id = id
        self.title = title
        self.price = price
    }
}
