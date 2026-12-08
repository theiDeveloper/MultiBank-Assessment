//
//  Composition.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation

// MARK: - Composition

@MainActor
enum Composition {
    static let feedURL = URL(string: "wss://ws.postman-echo.com/raw")!

    static func makeMarketDataStore() -> MarketDataStore {
        let url = feedURL
        let feed = WebSocketPriceFeed(
            tickers: StockCatalog.all.map(\.ticker),
            tickInterval: .milliseconds(800),
            makeConnection: { URLSessionWebSocketConnection(url: url) }
        )
        let store = MarketDataStore(feed: feed)
        store.observe()
        return store
    }
}
