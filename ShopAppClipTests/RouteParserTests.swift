import XCTest
import ShopCore

final class RouteParserTests: XCTestCase {
    func testCatalogURLParses() {
        let url = URL(string: "https://shop.reactivapp.com/collections/all")!
        XCTAssertEqual(AppRoute.from(url: url), .catalog)
    }

    func testProductURLParses() {
        let url = URL(string: "https://shop.reactivapp.com/product/hoodie-black")!
        XCTAssertEqual(AppRoute.from(url: url), .product(handle: "hoodie-black"))
    }

    func testUnsupportedHostReturnsNil() {
        let url = URL(string: "https://example.com/product/hoodie-black")!
        XCTAssertNil(AppRoute.from(url: url))
    }
}
