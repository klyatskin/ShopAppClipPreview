import SwiftUI
import ShopCore

struct AsyncStateView<Value, LoadedContent: View, LoadingContent: View, EmptyContent: View, ErrorContent: View>: View {
    let state: Loadable<Value>
    let isEmpty: (Value) -> Bool
    @ViewBuilder let loaded: (Value) -> LoadedContent
    @ViewBuilder let loading: () -> LoadingContent
    @ViewBuilder let empty: () -> EmptyContent
    @ViewBuilder let failed: (UserFacingError) -> ErrorContent

    var body: some View {
        switch state {
        case .idle, .loading:
            loading()
        case let .loaded(value):
            if isEmpty(value) {
                empty()
            } else {
                loaded(value)
            }
        case let .failed(error):
            failed(error)
        }
    }
}
