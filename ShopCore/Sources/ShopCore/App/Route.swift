import Foundation

public enum AppRoute: Hashable {
    case catalog
    case product(handle: String)

    public static func from(url: URL) -> AppRoute? {
        guard url.host?.lowercased() == "shop.reactivapp.com" else {
            return nil
        }

        let components = url.pathComponents.filter { $0 != "/" }
        guard components.count >= 2 else {
            return nil
        }

        if components[0] == "collections", components[1] == "all" {
            return .catalog
        }

        if components[0] == "product", !components[1].isEmpty {
            return .product(handle: components[1].lowercased())
        }

        return nil
    }
}
