//
//  SymbolDetailViewModel.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation
import Observation

// MARK: - SymbolDetailViewModel

@MainActor
@Observable
final class SymbolDetailViewModel {
    let stock: Stock

    private let store: MarketDataStore

    init(stock: Stock, store: MarketDataStore) {
        self.stock = stock
        self.store = store
    }

    var quote: Quote? { store.quote(for: stock.ticker) }
    var connectionState: ConnectionState { store.connectionState }
    var aboutTitle: String { "About \(stock.name)" }

    func screenAppeared() async {
        await store.focus(stock.ticker)
    }

    func screenDisappeared() async {
        await store.focus(nil)
    }
}
