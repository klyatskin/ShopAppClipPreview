import Foundation
import ShopCore

struct CartViewModel {
    let coordinator: AppCoordinator

    var items: [CartItem] {
        coordinator.cartItems
    }

    var summary: CartSummary {
        coordinator.cartSummary
    }

    func increment(variantID: String) {
        coordinator.incrementQuantity(variantID: variantID)
    }

    func decrement(variantID: String) {
        coordinator.decrementQuantity(variantID: variantID)
    }

    func browseProducts() {
        coordinator.openCatalog()
    }
}
