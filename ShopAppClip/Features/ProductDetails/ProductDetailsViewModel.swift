import Foundation
import ShopCore

struct ProductDetailsViewModel {
    let coordinator: AppCoordinator
    let handle: String

    var productsState: Loadable<[Product]> {
        coordinator.productsState
    }

    var product: Product? {
        coordinator.product(for: handle)
    }

    func refresh() {
        coordinator.reloadProducts()
    }

    func addToCart(product: Product, variant: ProductVariant) {
        coordinator.addToCart(product: product, variant: variant)
    }
}
