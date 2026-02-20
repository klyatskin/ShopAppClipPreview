import SwiftUI
import ShopCore

struct CatalogView: View {
    @EnvironmentObject private var coordinator: AppCoordinator

    private var viewModel: CatalogViewModel {
        CatalogViewModel(coordinator: coordinator)
    }

    var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            AsyncStateView(
                state: viewModel.productsState,
                isEmpty: { $0.isEmpty },
                loaded: { products in
                    List(products) { product in
                        NavigationLink(value: AppRoute.product(handle: product.handle)) {
                            ProductRow(product: product)
                        }
                        .accessibilityHint("Opens product details")
                    }
                    .listStyle(.plain)
                },
                loading: {
                    ProgressView("Loading products…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                },
                empty: {
                    ContentUnavailableView(
                        "No products available",
                        systemImage: "shippingbox",
                        description: Text("Try again in a moment.")
                    )
                },
                failed: { error in
                    ErrorStateView(error: error) {
                        viewModel.refresh()
                    }
                }
            )
            .refreshable {
                await coordinator.reloadProductsAsync()
            }
            .navigationTitle("Products")
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .catalog:
                    EmptyView()
                case let .product(handle):
                    ProductDetailsView(handle: handle)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        coordinator.isShowingCart = true
                    } label: {
                        Label("Cart", systemImage: "cart")
                            .overlay(alignment: .topTrailing) {
                                if viewModel.cartItemCount > 0 {
                                    Text("\(viewModel.cartItemCount)")
                                        .font(.caption2.bold())
                                        .padding(4)
                                        .foregroundStyle(.white)
                                        .background(Color.red)
                                        .clipShape(Circle())
                                        .offset(x: 8, y: -8)
                                }
                            }
                    }
                    .accessibilityLabel("Cart")
                    .accessibilityHint("Shows your cart")
                }
            }
            .sheet(isPresented: $coordinator.isShowingCart) {
                NavigationStack {
                    CartView()
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let bannerMessage = coordinator.bannerMessage {
                    Text(bannerMessage)
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(.thinMaterial)
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .onChange(of: coordinator.bannerMessage) { _, newMessage in
                guard newMessage != nil else { return }
                Task {
                    try? await Task.sleep(for: .seconds(2))
                    coordinator.bannerMessage = nil
                }
            }
        }
        .task {
            await viewModel.onAppear()
        }
    }
}

private struct ProductRow: View {
    let product: Product

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: product.imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 64, height: 64)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .font(.headline)
                    .lineLimit(2)

                PriceView(amount: product.startingPrice, font: .subheadline, color: .secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

private struct ErrorStateView: View {
    let error: UserFacingError
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label(error.title, systemImage: "wifi.exclamationmark")
        } description: {
            Text(error.message)
        } actions: {
            Button(error.actionTitle, action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}
