//
//  SymbolListViewModel.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation
import Observation

// MARK: - SymbolRowItem

struct SymbolRowItem: Identifiable, Equatable {
    let stock: Stock
    let quote: Quote?

    var id: String { stock.ticker }
}

// MARK: - SymbolListViewModel

@MainActor
@Observable
final class SymbolListViewModel {
    var sortOrder: SortOrder = .alphabetical {
        didSet { frozenOrder = sortOrder.sorted(stocks, quotes: store.quotes) }
    }

    private var frozenOrder: [Stock]

    private let store: MarketDataStore
    private let stocks: [Stock]

    init(store: MarketDataStore, stocks: [Stock] = StockCatalog.all) {
        self.store = store
        self.stocks = stocks
        self.frozenOrder = SortOrder.alphabetical.sorted(stocks, quotes: [:])
    }

    var rows: [SymbolRowItem] {
        frozenOrder.map { stock in
            SymbolRowItem(stock: stock, quote: store.quote(for: stock.ticker))
        }
    }

    var connectionState: ConnectionState { store.connectionState }
    var isConnected: Bool { store.isConnected }

    func toggleFeed() async {
        await store.toggleFeed()
    }

    func rowAppeared(_ ticker: String) async {
        await store.setVisible(ticker, true)
    }

    func rowDisappeared(_ ticker: String) async {
        await store.setVisible(ticker, false)
    }
}
