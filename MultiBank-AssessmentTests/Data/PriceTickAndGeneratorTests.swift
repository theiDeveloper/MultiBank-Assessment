//
//  PriceTickAndGeneratorTests.swift
//  MultiBank-AssessmentTests
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation
import Testing
@testable import MultiBank_Assessment

// MARK: - PriceTickMessageTests

@Suite("PriceTickMessage")
struct PriceTickMessageTests {
    @Test("Encoding then decoding returns the same message")
    func roundTrip() throws {
        let message = PriceTickMessage(ticker: "AAPL", price: 101.5, openingPrice: 99.25)
        #expect(try PriceTickMessage.decode(message.encodedString()) == message)
    }

    @Test("Maps to a quote")
    func mapsToQuote() {
        let message = PriceTickMessage(ticker: "NVDA", price: 300, openingPrice: 250)
        #expect(message.quote == Fixtures.quote(price: 300, open: 250))
    }

    @Test("Text that is not a tick is rejected")
    func rejectsForeignText() {
        #expect(throws: DecodingError.self) {
            try PriceTickMessage.decode("hello")
        }
    }
}

// MARK: - RandomTickGeneratorTests

@Suite("RandomTickGenerator")
struct RandomTickGeneratorTests {
    @Test("Opening prices stay inside the configured range")
    func openingPriceRange() {
        var generator = SeededGenerator(seed: 1)
        for _ in 0..<1_000 {
            let price = RandomTickGenerator.openingPrice(using: &generator)
            #expect(RandomTickGenerator.openingPriceRange.contains(price))
        }
    }

    @Test("Each step moves the price by at most the maximum step fraction")
    func stepIsBounded() {
        var generator = SeededGenerator(seed: 2)
        var price = 100.0
        for _ in 0..<1_000 {
            let next = RandomTickGenerator.nextPrice(after: price, using: &generator)
            #expect(abs(next - price) / price <= RandomTickGenerator.maximumStepFraction + 0.0001)
            #expect(next > 0)
            price = next
        }
    }

    @Test("The same seed produces the same step")
    func deterministic() {
        var first = SeededGenerator(seed: 99)
        var second = SeededGenerator(seed: 99)
        #expect(RandomTickGenerator.nextPrice(after: 50, using: &first)
            == RandomTickGenerator.nextPrice(after: 50, using: &second))
    }
}
