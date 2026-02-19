import Foundation

public protocol ProductRepositoryProtocol {
    func loadProducts() async throws -> [Product]
}

public enum ProductRepositoryError: Error, Equatable {
    case transport
    case decode
    case empty
}

public struct ProductRepository: ProductRepositoryProtocol {
    public static let defaultFeedURL = URL(string: "https://gist.githubusercontent.com/tsopin/22b7b6b32cef24dbf3dd98ffcfb63b1a/raw/6f379a4730ceb3c625afbcb0427ca9db7f7f3b8b/testProducts.json")!

    public let apiClient: ProductAPIClientProtocol
    public let feedURL: URL

    public init(apiClient: ProductAPIClientProtocol = ProductAPIClient(), feedURL: URL = defaultFeedURL) {
        self.apiClient = apiClient
        self.feedURL = feedURL
    }

    public func loadProducts() async throws -> [Product] {
        let data = try await apiClient.fetchProductsData(from: feedURL)

        guard let object = try? JSONSerialization.jsonObject(with: data) else {
            throw ProductRepositoryError.decode
        }

        let parsed = parseProducts(from: object)
        guard !parsed.isEmpty else {
            throw ProductRepositoryError.empty
        }

        return parsed
    }

    private func parseProducts(from object: Any) -> [Product] {
        if let products = object as? [[String: Any]] {
            return products.compactMap(parseProduct)
        }

        guard let dictionary = object as? [String: Any] else {
            return []
        }

        let candidateKeys = ["products", "items", "data", "result"]
        for key in candidateKeys {
            if let nestedArray = dictionary[key] as? [[String: Any]] {
                return nestedArray.compactMap(parseProduct)
            }

            if let nestedDict = dictionary[key] as? [String: Any],
               let nestedArray = nestedDict["products"] as? [[String: Any]] {
                return nestedArray.compactMap(parseProduct)
            }
        }

        return []
    }

    private func parseProduct(from dictionary: [String: Any]) -> Product? {
        let handle = stringValue(dictionary, keys: ["handle", "slug"]).lowercased()
        let title = stringValue(dictionary, keys: ["title", "name"])

        guard !handle.isEmpty || !title.isEmpty else {
            return nil
        }

        let normalizedHandle = handle.isEmpty ? title.lowercased().replacingOccurrences(of: " ", with: "-") : handle
        let id = stringValue(dictionary, keys: ["id", "product_id", "gid", "admin_graphql_api_id"]).ifEmpty("product-\(normalizedHandle)")
        let description = stringValue(dictionary, keys: ["description", "body_html", "body", "summary"])
        let imageURL = parseImageURL(from: dictionary)

        let parsedVariants = parseVariants(from: dictionary)
        let variants: [ProductVariant]
        if parsedVariants.isEmpty {
            let fallbackPrice = decimalValue(dictionary, keys: ["price", "min_price", "amount"])
            variants = [
                ProductVariant(
                    id: "\(id)-default",
                    title: "Default",
                    price: fallbackPrice
                )
            ]
        } else {
            variants = parsedVariants
        }

        return Product(
            id: id,
            handle: normalizedHandle,
            title: title.ifEmpty("Untitled Product"),
            description: description,
            imageURL: imageURL,
            variants: variants
        )
    }

    private func parseVariants(from dictionary: [String: Any]) -> [ProductVariant] {
        guard let rawVariants = dictionary["variants"] as? [[String: Any]] else {
            return []
        }

        return rawVariants.enumerated().compactMap { index, variant in
            let id = stringValue(variant, keys: ["id", "variant_id", "gid", "admin_graphql_api_id"]).ifEmpty("variant-\(index)")
            let title = stringValue(variant, keys: ["title", "name"]).ifEmpty("Variant \(index + 1)")
            let price = decimalValue(variant, keys: ["price", "amount", "price_amount"])
            return ProductVariant(id: id, title: title, price: price)
        }
    }

    private func parseImageURL(from dictionary: [String: Any]) -> URL? {
        if let imageURLString = stringOptionalValue(dictionary, keys: ["image", "image_url", "featured_image"]) {
            return URL(string: imageURLString)
        }

        if let image = dictionary["image"] as? [String: Any],
           let urlString = stringOptionalValue(image, keys: ["src", "url"]) {
            return URL(string: urlString)
        }

        if let images = dictionary["images"] as? [[String: Any]],
           let first = images.first,
           let urlString = stringOptionalValue(first, keys: ["src", "url"]) {
            return URL(string: urlString)
        }

        if let images = dictionary["images"] as? [String],
           let first = images.first {
            return URL(string: first)
        }

        return nil
    }

    private func stringValue(_ dictionary: [String: Any], keys: [String]) -> String {
        stringOptionalValue(dictionary, keys: keys) ?? ""
    }

    private func stringOptionalValue(_ dictionary: [String: Any], keys: [String]) -> String? {
        for key in keys {
            if let value = dictionary[key] as? String {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    return trimmed
                }
            }

            if let number = dictionary[key] as? NSNumber {
                return number.stringValue
            }
        }

        return nil
    }

    private func decimalValue(_ dictionary: [String: Any], keys: [String]) -> Decimal {
        for key in keys {
            if let decimal = dictionary[key] as? Decimal {
                return decimal
            }

            if let number = dictionary[key] as? NSNumber {
                return number.decimalValue
            }

            if let string = dictionary[key] as? String,
               let decimal = parseDecimal(from: string) {
                return decimal
            }

            if let nested = dictionary[key] as? [String: Any] {
                // Handles shapes like { "price": { "amount": "49.99" } }.
                let nestedCandidate = decimalValue(nested, keys: ["amount", "value", "price", "price_amount"])
                if nestedCandidate != .zero {
                    return nestedCandidate
                }
            }
        }

        return .zero
    }

    private func parseDecimal(from raw: String) -> Decimal? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let direct = Decimal(string: trimmed, locale: Locale(identifier: "en_US_POSIX")) {
            return direct
        }

        // Strips currency symbols/text while keeping digits, sign, and decimal separator.
        let sanitized = trimmed.filter { character in
            character.isNumber || character == "." || character == "-" || character == ","
        }
        let normalized = sanitized.replacingOccurrences(of: ",", with: ".")
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}

private extension String {
    func ifEmpty(_ fallback: String) -> String {
        isEmpty ? fallback : self
    }
}
