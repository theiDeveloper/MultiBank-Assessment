//
//  MarketDataStore.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation
import Observation

// MARK: - MarketDataStore

@MainActor
@Observable
final class MarketDataStore {
    private(set) var quotes: [String: Quote] = [:]
    private(set) var connectionState: ConnectionState = .disconnected

    private let feed: PriceFeeding
    private var observationTask: Task<Void, Never>?
    private var visibleTickers: Set<String> = []
    private var focusedTicker: String?

    init(feed: PriceFeeding) {
        self.feed = feed
    }

    var isConnected: Bool { connectionState == .connected }

    func quote(for ticker: String) -> Quote? {
        quotes[ticker]
    }

    // Listens to feed events. Only the first call does anything.
    func observe() {
        guard observationTask == nil else { return }
        observationTask = Task { [feed, weak self] in
            for await event in feed.events {
                guard let self else { return }
                self.apply(event)
            }
        }
    }

    func toggleFeed() async {
        if isConnected {
            await feed.stop()
        } else {
            await feed.start()
        }
    }

    func setVisible(_ ticker: String, _ isVisible: Bool) async {
        if isVisible {
            visibleTickers.insert(ticker)
        } else {
            visibleTickers.remove(ticker)
        }
        await pushSubscription()
    }

    func focus(_ ticker: String?) async {
        focusedTicker = ticker
        await pushSubscription()
    }

    private func pushSubscription() async {
        let subscription: Set<String> = focusedTicker.map { Set([$0]) } ?? visibleTickers
        await feed.setSubscribedTickers(subscription)
    }

    func apply(_ event: FeedEvent) {
        switch event {
        case .quoteUpdated(let ticker, let quote):
            quotes[ticker] = quote
        case .connectionChanged(let state):
            connectionState = state
        }
    }
}
