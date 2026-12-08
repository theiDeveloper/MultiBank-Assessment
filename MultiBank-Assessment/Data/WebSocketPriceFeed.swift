//
//  WebSocketPriceFeed.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation

// MARK: - WebSocketPriceFeed

actor WebSocketPriceFeed: PriceFeeding {
    nonisolated let events: AsyncStream<FeedEvent>

    private let continuation: AsyncStream<FeedEvent>.Continuation
    private let tickers: [String]
    private let tickInterval: Duration
    private let makeConnection: @Sendable () -> any WebSocketConnection

    private var random = SystemRandomNumberGenerator()
    private var openingPrices: [String: Double] = [:]
    private var lastPrices: [String: Double] = [:]
    private var connection: (any WebSocketConnection)?
    private var tasks: [Task<Void, Never>] = []
    private var subscribed: Set<String> = []

    init(
        tickers: [String],
        tickInterval: Duration,
        makeConnection: @escaping @Sendable () -> any WebSocketConnection
    ) {
        let (stream, continuation) = AsyncStream.makeStream(of: FeedEvent.self)
        self.events = stream
        self.continuation = continuation
        self.tickers = tickers
        self.tickInterval = tickInterval
        self.makeConnection = makeConnection
    }

    func start() async {
        guard connection == nil else { return }
        let connection = makeConnection()
        self.connection = connection

        seedPricesIfNeeded()
        for ticker in tickers {
            let price = lastPrices[ticker] ?? 0
            continuation.yield(.quoteUpdated(
                ticker: ticker,
                quote: Quote(price: price, openingPrice: openingPrices[ticker] ?? price)
            ))
        }
        continuation.yield(.connectionChanged(.connected))

        tasks = [
            Task { await self.receiveLoop(connection) },
            Task { await self.sendLoop(connection) },
        ]
    }

    func stop() async {
        guard let connection else { return }
        await finish(connection)
    }

    func setSubscribedTickers(_ tickers: Set<String>) async {
        subscribed = tickers
    }

    // MARK: - Loops

    private func sendLoop(_ connection: any WebSocketConnection) async {
        while !Task.isCancelled {
            do {
                try await Task.sleep(for: tickInterval)
                try await sendRandomTick(over: connection)
            } catch is CancellationError {
                return
            } catch {
                await fail(connection)
                return
            }
        }
    }

    private func receiveLoop(_ connection: any WebSocketConnection) async {
        while !Task.isCancelled {
            do {
                let text = try await connection.receive()
                handleEcho(text)
            } catch is CancellationError {
                return
            } catch {
                await fail(connection)
                return
            }
        }
    }

    // MARK: - Work

    private func sendRandomTick(over connection: any WebSocketConnection) async throws {
        guard let ticker = subscribed.randomElement(using: &random) else { return }
        let current = lastPrices[ticker] ?? 0
        let next = RandomTickGenerator.nextPrice(after: current, using: &random)
        lastPrices[ticker] = next

        let message = PriceTickMessage(
            ticker: ticker,
            price: next,
            openingPrice: openingPrices[ticker] ?? next
        )
        try await connection.send(try message.encodedString())
    }

    private func handleEcho(_ text: String) {
        guard let tick = try? PriceTickMessage.decode(text) else { return }
        continuation.yield(.quoteUpdated(ticker: tick.ticker, quote: tick.quote))
    }

    private func seedPricesIfNeeded() {
        guard openingPrices.isEmpty else { return }
        for ticker in tickers {
            let opening = RandomTickGenerator.openingPrice(using: &random)
            openingPrices[ticker] = opening
            lastPrices[ticker] = opening
        }
    }

    private func fail(_ connection: any WebSocketConnection) async {
        guard self.connection === connection else { return }
        await finish(connection)
    }

    // Cancels the loops, closes the socket and reports disconnected.
    private func finish(_ connection: any WebSocketConnection) async {
        tasks.forEach { $0.cancel() }
        tasks = []
        self.connection = nil
        await connection.close()
        continuation.yield(.connectionChanged(.disconnected))
    }
}

// MARK: - PriceTickMessage

nonisolated struct PriceTickMessage: Codable, Equatable, Sendable {
    let ticker: String
    let price: Double
    let openingPrice: Double

    var quote: Quote {
        Quote(price: price, openingPrice: openingPrice)
    }

    func encodedString() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }

    static func decode(_ text: String) throws -> PriceTickMessage {
        try JSONDecoder().decode(PriceTickMessage.self, from: Data(text.utf8))
    }
}

// MARK: - RandomTickGenerator

nonisolated enum RandomTickGenerator {
    static let openingPriceRange: ClosedRange<Double> = 20...950
    static let maximumStepFraction = 0.015

    static func openingPrice(using generator: inout some RandomNumberGenerator) -> Double {
        roundedToCents(Double.random(in: openingPriceRange, using: &generator))
    }

    // Moves the price by a small random step.
    static func nextPrice(after current: Double, using generator: inout some RandomNumberGenerator) -> Double {
        let step = Double.random(in: -maximumStepFraction...maximumStepFraction, using: &generator)
        return max(0.01, roundedToCents(current * (1 + step)))
    }

    static func roundedToCents(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }
}
