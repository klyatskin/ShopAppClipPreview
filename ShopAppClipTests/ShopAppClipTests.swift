//
//  ShopAppClipTests.swift
//  ShopAppClipTests
//
//  Created by Konstantin Klyatskin on 2026-02-19.
//

import XCTest
import ShopCore

final class ShopAppClipSmokeTests: XCTestCase {
    func testMoneyFormatterFormatsDecimal() {
        let formatted = MoneyFormatter.string(from: Decimal(string: "49.99")!)
        XCTAssertTrue(formatted.contains("49.99") || formatted.contains("49,99"),
                      "Expected formatted price to contain 49.99, got \(formatted)")
    }
}
