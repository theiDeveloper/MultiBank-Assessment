//
//  ViewModelTests.swift
//  MultiBank-AssessmentTests
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Testing
@testable import MultiBank_Assessment

// MARK: - MarketDataStoreTests

@Suite("MarketDataStore")
@MainActor
struct MarketDataStoreTests {
    @Test("Quote events are stored by ticker, newest wins")
    func storesQuotes() {
        let store = MarketDataStore(feed: MockPriceFeed())
        store.apply(.quoteUpdated(ticker: "AAPL", quote: Fixtures.quote(price: 101, open: 100)))
        store.apply(.quoteUpdated(ticker: "AAPL", quote: Fixtures.quote(price: 102, open: 100)))

        #expect(store.quote(for: "AAPL")?.price == 102)
        #expect(store.quote(for: "NVDA") == nil)
    }

    @Test("Connection events update the state")
    func tracksConnection() {
        let store = MarketDataStore(feed: MockPriceFeed())
        #expect(store.isConnected == false)

        store.apply(.connectionChanged(.connected))
        #expect(store.isConnected)

        store.apply(.connectionChanged(.disconnected))
        #expect(store.connectionState == .disconnected)
    }

    @Test("Toggle starts a disconnected feed and stops a connected one")
    func toggleDrivesFeed() async {
        let feed = MockPriceFeed()
        let store = MarketDataStore(feed: feed)

        await store.toggleFeed()
        let starts = await feed.startCount
        #expect(starts == 1)

        store.apply(.connectionChanged(.connected))
        await store.toggleFeed()
        let stops = await feed.stopCount
        #expect(stops == 1)
    }
}

// MARK: - SymbolListViewModelTests

@Suite("SymbolListViewModel")
@MainActor
struct SymbolListViewModelTests {
    private let stocks = ["AAPL", "NVDA", "TSLA", "MSFT"].map(Fixtures.stock)

    private func makeStore() -> MarketDataStore {
        let store = MarketDataStore(feed: MockPriceFeed())
        store.apply(.quoteUpdated(ticker: "AAPL", quote: Fixtures.quote(price: 100, open: 100)))
        store.apply(.quoteUpdated(ticker: "NVDA", quote: Fixtures.quote(price: 300, open: 250)))
        store.apply(.quoteUpdated(ticker: "TSLA", quote: Fixtures.quote(price: 200, open: 210)))
        return store
    }

    @Test("Defaults to alphabetical order")
    func defaultOrder() {
        let viewModel = SymbolListViewModel(store: makeStore(), stocks: stocks)
        #expect(viewModel.sortOrder == .alphabetical)
        #expect(viewModel.rows.map(\.stock.ticker) == ["AAPL", "MSFT", "NVDA", "TSLA"])
    }

    @Test("Choosing price order sorts once, highest first")
    func priceOrder() {
        let viewModel = SymbolListViewModel(store: makeStore(), stocks: stocks)
        viewModel.sortOrder = .price
        #expect(viewModel.rows.map(\.stock.ticker) == ["NVDA", "TSLA", "AAPL", "MSFT"])
    }

    @Test("Choosing price change order sorts once, biggest gain first")
    func priceChangeOrder() {
        let viewModel = SymbolListViewModel(store: makeStore(), stocks: stocks)
        viewModel.sortOrder = .priceChange
        #expect(viewModel.rows.map(\.stock.ticker) == ["NVDA", "AAPL", "TSLA", "MSFT"])
    }

    @Test("Live updates change prices but never row positions")
    func liveUpdateKeepsOrder() {
        let store = makeStore()
        let viewModel = SymbolListViewModel(store: store, stocks: stocks)
        viewModel.sortOrder = .price
        let before = viewModel.rows.map(\.stock.ticker)

        store.apply(.quoteUpdated(ticker: "MSFT", quote: Fixtures.quote(price: 500, open: 50)))

        #expect(viewModel.rows.map(\.stock.ticker) == before)
        let msft = viewModel.rows.first { $0.stock.ticker == "MSFT" }
        #expect(msft?.quote?.price == 500)
    }

    @Test("Connection state is read from the store")
    func connectionState() {
        let store = makeStore()
        let viewModel = SymbolListViewModel(store: store, stocks: stocks)
        #expect(viewModel.isConnected == false)

        store.apply(.connectionChanged(.connected))
        #expect(viewModel.isConnected)
        #expect(viewModel.connectionState == .connected)
    }
}

@Suite("SymbolDetailViewModel")
@MainActor
struct SymbolDetailViewModelTests {
    @Test("Quote is nil until the first update, then follows the store")
    func followsStore() {
        let store = MarketDataStore(feed: MockPriceFeed())
        let viewModel = SymbolDetailViewModel(stock: Fixtures.stock("AAPL"), store: store)
        #expect(viewModel.quote == nil)

        store.apply(.quoteUpdated(ticker: "AAPL", quote: Fixtures.quote(price: 120, open: 100)))
        #expect(viewModel.quote == Fixtures.quote(price: 120, open: 100))
    }

    @Test("Connection state is shown from the store")
    func connectionState() {
        let store = MarketDataStore(feed: MockPriceFeed())
        let viewModel = SymbolDetailViewModel(stock: Fixtures.stock("AAPL"), store: store)

        store.apply(.connectionChanged(.connected))
        #expect(viewModel.connectionState == .connected)
    }

    @Test("About title includes the company name")
    func aboutTitle() {
        let store = MarketDataStore(feed: MockPriceFeed())
        let viewModel = SymbolDetailViewModel(stock: Fixtures.stock("AAPL"), store: store)
        #expect(viewModel.aboutTitle == "About AAPL Inc.")
    }
}

@Suite("Visibility and detail focus")
@MainActor
struct VisibilityAndFocusTests {
    @Test("Visible rows are pushed to the feed")
    func pushesVisibleTickers() async {
        let feed = MockPriceFeed()
        let store = MarketDataStore(feed: feed)
        await store.setVisible("AAPL", true)
        await store.setVisible("NVDA", true)
        await store.setVisible("AAPL", false)

        let subscribed = await feed.subscribed
        #expect(subscribed == ["NVDA"])
    }

    @Test("Focusing a stock subscribes only to it")
    func focusLimitsSubscription() async {
        let feed = MockPriceFeed()
        let store = MarketDataStore(feed: feed)
        await store.setVisible("AAPL", true)
        await store.setVisible("NVDA", true)
        await store.focus("TSLA")

        let subscribed = await feed.subscribed
        #expect(subscribed == ["TSLA"])
    }

    @Test("Clearing focus restores the visible rows")
    func clearingFocusRestoresVisible() async {
        let feed = MockPriceFeed()
        let store = MarketDataStore(feed: feed)
        await store.setVisible("AAPL", true)
        await store.focus("TSLA")
        await store.focus(nil)

        let subscribed = await feed.subscribed
        #expect(subscribed == ["AAPL"])
    }

    @Test("Focus never stops or restarts the connection")
    func focusKeepsConnection() async {
        let feed = MockPriceFeed()
        let store = MarketDataStore(feed: feed)
        store.apply(.connectionChanged(.connected))

        await store.focus("AAPL")
        await store.focus(nil)

        let starts = await feed.startCount
        let stops = await feed.stopCount
        #expect(starts == 0)
        #expect(stops == 0)
    }
}
