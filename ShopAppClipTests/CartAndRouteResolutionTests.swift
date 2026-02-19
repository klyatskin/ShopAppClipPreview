import XCTest
import ShopCore

@MainActor
final class CartAndRouteResolutionTests: XCTestCase {
    func testAddIncrementDecrementAndTotals() {
        let coordinator = AppCoordinator(repository: MockRepository(products: []))
        let product = Product(
            id: "p1",
            handle: "hoodie",
            title: "Hoodie",
            description: "Warm",
            imageURL: nil,
            variants: [ProductVariant(id: "v1", title: "M", price: Decimal(string: "10")!)]
        )
        let variant = product.variants[0]

        coordinator.addToCart(product: product, variant: variant)
        coordinator.incrementQuantity(variantID: "v1")

        XCTAssertEqual(coordinator.cartItems.first?.quantity, 2)
        XCTAssertEqual(coordinator.cartSummary.itemCount, 2)
        XCTAssertEqual(coordinator.cartSummary.subtotal, Decimal(string: "20"))

        coordinator.decrementQuantity(variantID: "v1")
        coordinator.decrementQuantity(variantID: "v1")
        XCTAssertTrue(coordinator.cartItems.isEmpty)
    }

    func testDeepLinkKnownHandleNavigatesToProduct() async {
        let product = Product(
            id: "p1",
            handle: "hoodie",
            title: "Hoodie",
            description: "Warm",
            imageURL: nil,
            variants: [ProductVariant(id: "v1", title: "M", price: Decimal(string: "10")!)]
        )
        let coordinator = AppCoordinator(repository: MockRepository(products: [product]))

        coordinator.handleIncomingURL(URL(string: "https://shop.reactivapp.com/product/hoodie")!)

        try? await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertEqual(coordinator.navigationPath, [.product(handle: "hoodie")])
    }

    func testDeepLinkUnknownHandleFallsBackToCatalog() async {
        let coordinator = AppCoordinator(repository: MockRepository(products: []))

        coordinator.handleIncomingURL(URL(string: "https://shop.reactivapp.com/product/missing")!)

        try? await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertTrue(coordinator.navigationPath.isEmpty)
    }
}

private struct MockRepository: ProductRepositoryProtocol {
    let products: [Product]

    func loadProducts() async throws -> [Product] {
        products
    }
}
