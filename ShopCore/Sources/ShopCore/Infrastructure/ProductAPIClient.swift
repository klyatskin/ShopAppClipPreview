import Foundation

public protocol ProductAPIClientProtocol {
    func fetchProductsData(from url: URL) async throws -> Data
}

public struct ProductAPIClient: ProductAPIClientProtocol {
    public init() {}

    public func fetchProductsData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 15

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ProductRepositoryError.transport
        }

        return data
    }
}
