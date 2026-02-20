import SwiftUI
import ShopCore

struct CartView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.dismiss) private var dismiss

    private var viewModel: CartViewModel {
        CartViewModel(coordinator: coordinator)
    }

    var body: some View {
        Group {
            if viewModel.items.isEmpty {
                ContentUnavailableView {
                    Label("Your cart is empty", systemImage: "cart")
                } description: {
                    Text("Add products from the catalog to continue.")
                } actions: {
                    Button("Browse Products") {
                        dismiss()
                        viewModel.browseProducts()
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    ForEach(viewModel.items) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.productTitle)
                                .font(.headline)
                            Text(item.variant.title)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            HStack {
                                StepperControls(
                                    quantity: item.quantity,
                                    onIncrement: { viewModel.increment(variantID: item.variant.id) },
                                    onDecrement: { viewModel.decrement(variantID: item.variant.id) }
                                )
                                Spacer()
                                PriceView(amount: item.lineTotal, font: .body.weight(.semibold), color: .primary)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section("Summary") {
                        summaryRow(title: "Subtotal", amount: viewModel.summary.subtotal)
                        summaryRow(title: "Total (excl. tax)", amount: viewModel.summary.total)
                        HStack {
                            Text("Items")
                            Spacer()
                            Text("\(viewModel.summary.itemCount)")
                                .fontWeight(.semibold)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Cart")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close") {
                    dismiss()
                }
            }
        }
    }

    private func summaryRow(title: String, amount: Decimal) -> some View {
        HStack {
            Text(title)
            Spacer()
            PriceView(amount: amount, font: .body.weight(.semibold), color: .primary)
        }
    }
}

private struct StepperControls: View {
    let quantity: Int
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Button(action: onDecrement) {
                Image(systemName: "minus.circle.fill")
                    .font(.title3)
            }
            .accessibilityLabel("Decrease quantity")

            Text("\(quantity)")
                .font(.body.monospacedDigit())
                .frame(minWidth: 24)

            Button(action: onIncrement) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
            }
            .accessibilityLabel("Increase quantity")
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
    }
}
