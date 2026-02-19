import Foundation

public struct Product: Identifiable, Equatable {
    public let id: String
    public let handle: String
    public let title: String
    public let description: String
    public let imageURL: URL?
    public let variants: [ProductVariant]

    public init(id: String, handle: String, title: String, description: String, imageURL: URL?, variants: [ProductVariant]) {
        self.id = id
        self.handle = handle
        self.title = title
        self.description = description
        self.imageURL = imageURL
        self.variants = variants
    }

    public var startingPrice: Decimal {
        variants.map(\.price).min() ?? .zero
    }
}
