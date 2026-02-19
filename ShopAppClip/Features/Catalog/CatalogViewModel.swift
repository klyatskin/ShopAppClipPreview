import Foundation
import ShopCore

struct CatalogViewModel {
    let coordinator: AppCoordinator

    var productsState: Loadable<[Product]> {
        coordinator.productsState
    }

    var cartItemCount: Int {
        coordinator.cartSummary.itemCount
    }

    func refresh() {
        coordinator.reloadProducts()
    }

    func onAppear() async {
        await coordinator.loadProductsIfNeeded()
    }
}
