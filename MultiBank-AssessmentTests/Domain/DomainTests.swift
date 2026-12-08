//
//  DomainTests.swift
//  MultiBank-AssessmentTests
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Testing
@testable import MultiBank_Assessment

// MARK: - QuoteTests

@Suite("Quote")
struct QuoteTests {
    @Test("Change and percent are measured against the opening price")
    func changeAndPercent() {
        let quote = Fixtures.quote(price: 110, open: 100)
        #expect(quote.change == 10)
        #expect(abs(quote.changePercent - 10) < 0.001)
    }

    @Test("Direction follows the sign of the change")
    func direction() {
        #expect(Fixtures.quote(price: 110, open: 100).direction == .up)
        #expect(Fixtures.quote(price: 90, open: 100).direction == .down)
        #expect(Fixtures.quote(price: 100, open: 100).direction == .flat)
    }

    @Test("A zero opening price yields zero percent instead of infinity")
    func zeroOpeningPrice() {
        #expect(Fixtures.quote(price: 5, open: 0).changePercent == 0)
    }
}

// MARK: - SortOrderTests

@Suite("SortOrder")
struct SortOrderTests {
    private let stocks = ["AAPL", "NVDA", "TSLA", "MSFT"].map(Fixtures.stock)
    private let quotes = [
        "AAPL": Fixtures.quote(price: 100, open: 100),   // 0%
        "NVDA": Fixtures.quote(price: 300, open: 250),   // +20%
        "TSLA": Fixtures.quote(price: 200, open: 210),   // -4.76%
    ]

    @Test("Price sorts descending")
    func byPrice() {
        let sorted = SortOrder.price.sorted(stocks, quotes: quotes).map(\.ticker)
        #expect(sorted == ["NVDA", "TSLA", "AAPL", "MSFT"])
    }

    @Test("Price change sorts descending by percent")
    func byPriceChange() {
        let sorted = SortOrder.priceChange.sorted(stocks, quotes: quotes).map(\.ticker)
        #expect(sorted == ["NVDA", "AAPL", "TSLA", "MSFT"])
    }

    @Test("Equal values fall back to ticker order")
    func tieBreak() {
        let tied = ["TSLA", "AAPL"]
        let tiedQuotes = [
            "TSLA": Fixtures.quote(price: 10, open: 10),
            "AAPL": Fixtures.quote(price: 10, open: 10),
        ]
        let sorted = SortOrder.price.sorted(tied.map(Fixtures.stock), quotes: tiedQuotes).map(\.ticker)
        #expect(sorted == ["AAPL", "TSLA"])
    }
}

// MARK: - StockCatalogTests

@Suite("StockCatalog")
struct StockCatalogTests {
    @Test("Catalog has 25 unique symbols so the list scrolls")
    func size() {
        #expect(StockCatalog.all.count == 25)
        #expect(Set(StockCatalog.all.map(\.ticker)).count == 25)
    }
}

@Suite("SortOrder alphabetical")
struct AlphabeticalSortTests {
    @Test("Alphabetical ignores prices")
    func ignoresQuotes() {
        let stocks = ["TSLA", "AAPL"].map(Fixtures.stock)
        let quotes = ["TSLA": Fixtures.quote(price: 999, open: 1)]
        #expect(SortOrder.alphabetical.sorted(stocks, quotes: quotes).map(\.ticker) == ["AAPL", "TSLA"])
    }
}
