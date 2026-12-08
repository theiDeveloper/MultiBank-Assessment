//
//  TestDoubles.swift
//  MultiBank-AssessmentTests
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation
@testable import MultiBank_Assessment

// MARK: - MockWebSocketConnection

actor MockWebSocketConnection: WebSocketConnection {
    private(set) var sentMessages: [String] = []
    private(set) var isClosed = false
    private var queued: [String] = []
    private var waiter: CheckedContinuation<String, Error>?
    private var isFailed = false

    // Simulates a dropped connection.
    func fail() {
        isFailed = true
        waiter?.resume(throwing: URLError(.networkConnectionLost))
        waiter = nil
    }

    func send(_ text: String) async throws {
        sentMessages.append(text)
        if let waiter {
            self.waiter = nil
            waiter.resume(returning: text)
        } else {
            queued.append(text)
        }
    }

    func receive() async throws -> String {
        if isFailed { throw URLError(.networkConnectionLost) }
        if !queued.isEmpty { return queued.removeFirst() }
        return try await withCheckedThrowingContinuation { continuation in
            waiter = continuation
        }
    }

    func close() async {
        isClosed = true
        waiter?.resume(throwing: CancellationError())
        waiter = nil
    }
}

// MARK: - MockPriceFeed

actor MockPriceFeed: PriceFeeding {
    nonisolated let events: AsyncStream<FeedEvent>
    private(set) var startCount = 0
    private(set) var stopCount = 0
    private(set) var subscribed: Set<String> = []

    init() {
        events = AsyncStream { $0.finish() }
    }

    func start() async {
        startCount += 1
    }

    func stop() async {
        stopCount += 1
    }

    func setSubscribedTickers(_ tickers: Set<String>) async {
        subscribed = tickers
    }
}

// MARK: - SeededGenerator

nonisolated struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    nonisolated mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

// MARK: - Fixtures

enum Fixtures {
    static func stock(_ ticker: String) -> Stock {
        Stock(ticker: ticker, name: "\(ticker) Inc.", summary: "Summary for \(ticker).")
    }

    static func quote(price: Double, open: Double) -> Quote {
        Quote(price: price, openingPrice: open)
    }
}

// MARK: - FeedEvent + Test Helpers

extension FeedEvent {
    var quoteTicker: String? {
        if case .quoteUpdated(let ticker, _) = self { return ticker }
        return nil
    }
}
