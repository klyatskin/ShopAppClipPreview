import Foundation

public enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(UserFacingError)

    public var value: Value? {
        if case let .loaded(value) = self {
            return value
        }
        return nil
    }
}
