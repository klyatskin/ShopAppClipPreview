import Foundation
import Combine
import SwiftUI

@MainActor
public final class AppCoordinator: ObservableObject {
    @Published public private(set) var productsState: Loadable<[Product]> = .idle
    @Published public var navigationPath: [AppRoute] = []
    @Published public var isShowingCart = false
    @Published public var bannerMessage: String?

    @Published private var cart: [String: CartLine] = [:]
    private let repository: ProductRepositoryProtocol
    private var hasBootstrapped = false
    private var productsLoadTask: Task<[Product], Error>?
    private var pendingRoute: AppRoute?

    public init(repository: ProductRepositoryProtocol = ProductRepository()) {
        self.repository = repository
    }

    public var cartItems: [CartItem] {
        cart.values
            .map { CartItem(variant: $0.variant, productTitle: $0.productTitle, quantity: $0.quantity) }
            .sorted {
                if $0.productTitle == $1.productTitle {
                    return $0.variant.title < $1.variant.title
                }
                return $0.productTitle < $1.productTitle
            }
    }

    public var cartSummary: CartSummary {
        let subtotal = cartItems.reduce(Decimal.zero) { $0 + $1.lineTotal }
        let itemCount = cartItems.reduce(0) { $0 + $1.quantity }
        return CartSummary(subtotal: subtotal, total: subtotal, itemCount: itemCount)
    }

    public func bootstrapIfNeeded() {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true

        if let envURL = ProcessInfo.processInfo.environment["_XCAppClipURL"],
           let url = URL(string: envURL) {
            handleIncomingURL(url)
            return
        }

        Task {
            await loadProductsIfNeeded()
        }
    }

    public func handleIncomingURL(_ url: URL) {
        guard let route = AppRoute.from(url: url) else {
            bannerMessage = "Unsupported link. Showing catalog instead."
            withAnimation(.none) { navigationPath = [] }
            Task { await loadProductsIfNeeded() }
            return
        }

        pendingRoute = route
        if case let .product(handle) = route {
            // Go straight to details and let details screen show loading state.
            withAnimation(.none) {
                navigationPath = [.product(handle: handle)]
            }
        }
        Task {
            await loadProductsIfNeeded()
            applyPendingRouteIfPossible()
        }
    }

    public func loadProductsIfNeeded() async {
        if case .loaded = productsState {
            return
        }
        await loadProducts(force: false)
    }

    public func reloadProducts() {
        Task {
            await loadProducts(force: true)
        }
    }

    public func reloadProductsAsync() async {
        await loadProducts(force: true)
    }

    public func product(for handle: String) -> Product? {
        guard case let .loaded(products) = productsState else {
            return nil
        }
        return products.first { $0.handle.caseInsensitiveCompare(handle) == .orderedSame }
    }

    public func addToCart(product: Product, variant: ProductVariant) {
        if var existing = cart[variant.id] {
            existing.quantity += 1
            cart[variant.id] = existing
        } else {
            cart[variant.id] = CartLine(variant: variant, productTitle: product.title, quantity: 1)
        }

        bannerMessage = "Added to cart"
    }

    public func incrementQuantity(variantID: String) {
        guard var line = cart[variantID] else { return }
        line.quantity += 1
        cart[variantID] = line
    }

    public func decrementQuantity(variantID: String) {
        guard var line = cart[variantID] else { return }
        line.quantity -= 1
        if line.quantity <= 0 {
            cart.removeValue(forKey: variantID)
        } else {
            cart[variantID] = line
        }
    }

    public func openCatalog() {
        withAnimation(.none) { navigationPath = [] }
        pendingRoute = nil
    }

    private func applyPendingRouteIfPossible() {
        guard let route = pendingRoute else { return }

        switch route {
        case .catalog:
            apply(route: route)
            pendingRoute = nil
        case .product:
            guard case .loaded = productsState else { return }
            apply(route: route)
            pendingRoute = nil
        }
    }

    private func apply(route: AppRoute) {
        switch route {
        case .catalog:
            withAnimation(.none) { navigationPath = [] }
        case let .product(handle):
            if product(for: handle) != nil {
                withAnimation(.none) {
                    navigationPath = [.product(handle: handle)]
                }
            } else {
                withAnimation(.none) { navigationPath = [] }
                bannerMessage = "Product not found. Showing catalog."
            }
        }
    }

    private func loadProducts(force: Bool) async {
        if force {
            productsLoadTask?.cancel()
            productsLoadTask = nil
        }

        if !force, let inFlightTask = productsLoadTask {
            _ = try? await inFlightTask.value
            return
        }

        productsState = .loading
        let loadTask = Task { try await repository.loadProducts() }
        productsLoadTask = loadTask

        do {
            let products = try await loadTask.value
            productsState = .loaded(products)
            applyPendingRouteIfPossible()
        } catch is CancellationError {
            productsLoadTask = nil
            return
        } catch let error as ProductRepositoryError {
            productsState = .failed(Self.userFacingError(for: error))
        } catch {
            productsState = .failed(
                UserFacingError(
                    title: "Couldn’t load products",
                    message: "Please check your network and try again.",
                    actionTitle: "Retry"
                )
            )
        }

        productsLoadTask = nil
    }

    private static func userFacingError(for error: ProductRepositoryError) -> UserFacingError {
        switch error {
        case .transport:
            return UserFacingError(
                title: "Network error",
                message: "We couldn’t reach the product feed. Please try again.",
                actionTitle: "Retry"
            )
        case .decode:
            return UserFacingError(
                title: "Data error",
                message: "The product feed format is unexpected.",
                actionTitle: "Retry"
            )
        case .empty:
            return UserFacingError(
                title: "No products",
                message: "No products are available right now.",
                actionTitle: "Retry"
            )
        }
    }
}

private struct CartLine {
    let variant: ProductVariant
    let productTitle: String
    var quantity: Int
}
