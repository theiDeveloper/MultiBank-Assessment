//
//  WebSocketPriceFeedTests.swift
//  MultiBank-AssessmentTests
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Testing
@testable import MultiBank_Assessment

// MARK: - WebSocketPriceFeedTests

@Suite("WebSocketPriceFeed")
struct WebSocketPriceFeedTests {
    @Test("Start emits one quote per ticker, then connected", .timeLimit(.minutes(1)))
    func startEmitsSnapshotThenConnected() async {
        let connection = MockWebSocketConnection()
        let feed = WebSocketPriceFeed(tickers: ["AAPL", "NVDA"], tickInterval: .seconds(10)) { connection }

        await feed.start()
        var iterator = feed.events.makeAsyncIterator()
        let first = await iterator.next()
        let second = await iterator.next()
        let third = await iterator.next()
        await feed.stop()

        #expect(first?.quoteTicker == "AAPL")
        #expect(second?.quoteTicker == "NVDA")
        #expect(third == .connectionChanged(.connected))
    }

    @Test("Sent ticks are echoed back and become quote updates", .timeLimit(.minutes(1)))
    func echoedTicksBecomeQuotes() async throws {
        let connection = MockWebSocketConnection()
        let tickers = ["AAPL", "NVDA"]
        let feed = WebSocketPriceFeed(tickers: tickers, tickInterval: .milliseconds(5)) { connection }

        await feed.start()
        var received: [FeedEvent] = []
        for await event in feed.events {
            received.append(event)
            if received.count == 4 { break }   // 2 snapshots + connected + 1 echo
        }
        await feed.stop()

        let echoTicker = received[3].quoteTicker
        #expect(tickers.contains(echoTicker ?? ""))
        for text in await connection.sentMessages {
            #expect(tickers.contains(try PriceTickMessage.decode(text).ticker))
        }
    }

    @Test("Stop closes the connection and reports disconnected", .timeLimit(.minutes(1)))
    func stopClosesConnection() async {
        let connection = MockWebSocketConnection()
        let feed = WebSocketPriceFeed(tickers: ["AAPL"], tickInterval: .seconds(10)) { connection }

        await feed.start()
        await feed.stop()
        #expect(await connection.isClosed)

        var iterator = feed.events.makeAsyncIterator()
        var last: FeedEvent?
        for _ in 0..<3 { last = await iterator.next() }   // quote, connected, disconnected
        #expect(last == .connectionChanged(.disconnected))
    }

    @Test("A dropped connection reports disconnected on its own", .timeLimit(.minutes(1)))
    func dropReportsDisconnected() async {
        let connection = MockWebSocketConnection()
        let feed = WebSocketPriceFeed(tickers: ["AAPL"], tickInterval: .seconds(10)) { connection }

        await feed.start()
        await connection.fail()

        var iterator = feed.events.makeAsyncIterator()
        var last: FeedEvent?
        for _ in 0..<3 { last = await iterator.next() }
        #expect(last == .connectionChanged(.disconnected))
    }
}

@Suite("WebSocketPriceFeed visibility")
struct WebSocketPriceFeedVisibilityTests {
    @Test("Only subscribed tickers are sent", .timeLimit(.minutes(1)))
    func sendsOnlySubscribedTickers() async throws {
        let connection = MockWebSocketConnection()
        let feed = WebSocketPriceFeed(tickers: ["AAPL", "NVDA", "TSLA"], tickInterval: .milliseconds(5)) { connection }

        await feed.setSubscribedTickers(["NVDA"])
        await feed.start()
        try await Task.sleep(for: .milliseconds(100))
        await feed.stop()

        let sent = await connection.sentMessages
        #expect(!sent.isEmpty)
        for text in sent {
            #expect(try PriceTickMessage.decode(text).ticker == "NVDA")
        }
    }

    @Test("Nothing is sent when no ticker is visible", .timeLimit(.minutes(1)))
    func sendsNothingWhenNothingVisible() async throws {
        let connection = MockWebSocketConnection()
        let feed = WebSocketPriceFeed(tickers: ["AAPL"], tickInterval: .milliseconds(5)) { connection }

        await feed.setSubscribedTickers([])
        await feed.start()
        try await Task.sleep(for: .milliseconds(100))
        await feed.stop()

        #expect(await connection.sentMessages.isEmpty)
    }
}
