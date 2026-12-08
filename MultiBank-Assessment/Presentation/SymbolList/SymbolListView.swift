//
//  SymbolListView.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import SwiftUI

// MARK: - SymbolListView

struct SymbolListView: View {
    @State private var viewModel: SymbolListViewModel
    private let store: MarketDataStore

    init(store: MarketDataStore) {
        self.store = store
        _viewModel = State(initialValue: SymbolListViewModel(store: store))
    }

    var body: some View {
        List {
            Section {
                SortOrderPicker(selection: $viewModel.sortOrder)
            }

            Section("Symbols") {
                ForEach(viewModel.rows) { row in
                    NavigationLink(value: row.stock) {
                        SymbolRowView(stock: row.stock, quote: row.quote)
                    }
                    .onAppear { Task { await viewModel.rowAppeared(row.stock.ticker) } }
                    .onDisappear { Task { await viewModel.rowDisappeared(row.stock.ticker) } }
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            FeedHeaderView(
                state: viewModel.connectionState,
                isConnected: viewModel.isConnected,
                onToggle: { Task { await viewModel.toggleFeed() } }
            )
        }
        .navigationTitle("Stocks")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Stock.self) { stock in
            SymbolDetailView(stock: stock, store: store)
        }
    }
}
