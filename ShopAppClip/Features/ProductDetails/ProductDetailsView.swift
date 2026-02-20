import SwiftUI
import ShopCore

struct ProductDetailsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator

    let handle: String

    @State private var selectedVariantID: String?

    private var viewModel: ProductDetailsViewModel {
        ProductDetailsViewModel(coordinator: coordinator, handle: handle)
    }

    var body: some View {
        Group {
            switch viewModel.productsState {
            case .idle, .loading:
                ProgressView("Loading product…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case let .failed(error):
                ContentUnavailableView {
                    Label(error.title, systemImage: "wifi.exclamationmark")
                } description: {
                    Text(error.message)
                } actions: {
                    Button(error.actionTitle) {
                        viewModel.refresh()
                    }
                    .buttonStyle(.borderedProminent)
                }
            case .loaded:
                detailsContent
            }
        }
        .navigationTitle(viewModel.product?.title ?? "Product")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var detailsContent: some View {
        if let product = viewModel.product {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AsyncImage(url: product.imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 240)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        default:
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(.secondarySystemBackground))
                                .frame(height: 240)
                                .overlay {
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundStyle(.secondary)
                                }
                        }
                    }

                    Text(product.title)
                        .font(.title2.weight(.semibold))

                    if !product.description.isEmpty {
                        Text(product.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    variantPicker(for: product)

                    Button {
                        guard let variant = selectedVariant(for: product) else { return }
                        viewModel.addToCart(product: product, variant: variant)
                    } label: {
                        Text("Add to Cart")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedVariant(for: product) == nil)
                    .accessibilityHint("Adds selected variant to cart")
                }
                .padding()
            }
            .onAppear {
                if selectedVariantID == nil {
                    selectedVariantID = product.variants.first?.id
                }
            }
        } else {
            ContentUnavailableView {
                Label("Product not found", systemImage: "magnifyingglass")
            } description: {
                Text("This product link may be outdated.")
            } actions: {
                Button("Back to Catalog") {
                    coordinator.openCatalog()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    @ViewBuilder
    private func variantPicker(for product: Product) -> some View {
        if product.variants.count <= 3 {
            Picker("Variant", selection: Binding(
                get: { selectedVariantID ?? product.variants.first?.id ?? "" },
                set: { selectedVariantID = $0 }
            )) {
                ForEach(product.variants) { variant in
                    Text("\(variant.title) • \(MoneyFormatter.string(from: variant.price))")
                        .tag(variant.id)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Variant")
        } else {
            Picker("Variant", selection: Binding(
                get: { selectedVariantID ?? product.variants.first?.id ?? "" },
                set: { selectedVariantID = $0 }
            )) {
                ForEach(product.variants) { variant in
                    Text("\(variant.title) • \(MoneyFormatter.string(from: variant.price))")
                        .tag(variant.id)
                }
            }
            .pickerStyle(.menu)
            .accessibilityLabel("Variant")
        }

        if let selectedVariant = selectedVariant(for: product) {
            PriceView(amount: selectedVariant.price, font: .title3.weight(.semibold), color: .primary)
        }
    }

    private func selectedVariant(for product: Product) -> ProductVariant? {
        guard let selectedVariantID else {
            return product.variants.first
        }

        return product.variants.first { $0.id == selectedVariantID } ?? product.variants.first
    }
}
