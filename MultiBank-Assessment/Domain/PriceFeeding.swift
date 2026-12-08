//
//  PriceFeeding.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

// MARK: - ConnectionState

nonisolated enum ConnectionState: Equatable, Sendable {
    case connected
    case disconnected
}

// MARK: - FeedEvent

nonisolated enum FeedEvent: Equatable, Sendable {
    case quoteUpdated(ticker: String, quote: Quote)
    case connectionChanged(ConnectionState)
}

// MARK: - PriceFeeding

nonisolated protocol PriceFeeding: Sendable {
    nonisolated var events: AsyncStream<FeedEvent> { get }
    nonisolated func start() async
    nonisolated func stop() async
    nonisolated func setSubscribedTickers(_ tickers: Set<String>) async
}
