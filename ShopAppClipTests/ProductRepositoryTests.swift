import XCTest
import ShopCore

final class ProductRepositoryTests: XCTestCase {
    func testLoadProductsFromValidJSON() async throws {
        let json = """
        {
          "products": [
            {
              "id": "1",
              "handle": "hoodie-black",
              "title": "Black Hoodie",
              "description": "Cozy",
              "image": { "src": "https://example.com/img.png" },
              "variants": [
                { "id": "v1", "title": "M", "price": "49.99" }
              ]
            }
          ]
        }
        """.data(using: .utf8)!

        let repository = ProductRepository(apiClient: MockClient(data: json))
        let products = try await repository.loadProducts()

        XCTAssertEqual(products.count, 1)
        XCTAssertEqual(products.first?.handle, "hoodie-black")
        XCTAssertEqual(products.first?.variants.count, 1)
    }

    func testMalformedJSONThrowsDecodeError() async {
        let json = "{ not-json }".data(using: .utf8)!
        let repository = ProductRepository(apiClient: MockClient(data: json))

        do {
            _ = try await repository.loadProducts()
            XCTFail("Expected decode error")
        } catch let error as ProductRepositoryError {
            XCTAssertEqual(error, .decode)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testMissingVariantFallsBackToDefaultVariant() async throws {
        let json = """
        {
          "products": [
            {
              "id": "1",
              "handle": "cap-blue",
              "title": "Blue Cap",
              "price": "9.99"
            }
          ]
        }
        """.data(using: .utf8)!

        let repository = ProductRepository(apiClient: MockClient(data: json))
        let products = try await repository.loadProducts()

        XCTAssertEqual(products.first?.variants.count, 1)
        XCTAssertEqual(products.first?.variants.first?.title, "Default")
    }
}

private struct MockClient: ProductAPIClientProtocol {
    let data: Data

    func fetchProductsData(from url: URL) async throws -> Data {
        data
    }
}
