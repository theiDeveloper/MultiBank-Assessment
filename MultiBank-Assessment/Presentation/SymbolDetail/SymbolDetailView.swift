//
//  SymbolDetailView.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import SwiftUI

// MARK: - SymbolDetailView

struct SymbolDetailView: View {
    @State private var viewModel: SymbolDetailViewModel

    init(stock: Stock, store: MarketDataStore) {
        _viewModel = State(initialValue: SymbolDetailViewModel(stock: stock, store: store))
    }

    var body: some View {
        List {
            Section {
                ConnectionStatusView(state: viewModel.connectionState)
            }

            Section("Current Price") {
                if let quote = viewModel.quote {
                    PriceText(price: quote.price)
                    ChangeIndicator(quote: quote)
                } else {
                    Text("Waiting for the first update…")
                        .foregroundStyle(.secondary)
                }
            }

            Section(viewModel.aboutTitle) {
                Text(viewModel.stock.summary)
            }
        }
        .navigationTitle(viewModel.stock.ticker)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { Task { await viewModel.screenAppeared() } }
        .onDisappear { Task { await viewModel.screenDisappeared() } }
    }
}
