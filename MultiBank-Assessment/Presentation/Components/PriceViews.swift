//
//  PriceViews.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import SwiftUI

// MARK: - PriceText

struct PriceText: View {
    let price: Double

    var body: some View {
        Text(price, format: .currency(code: "USD"))
            .font(.body.monospacedDigit())
            .contentTransition(.numericText(value: price))
    }
}

// MARK: - ChangeIndicator

struct ChangeIndicator: View {
    let quote: Quote

    var body: some View {
        Label {
            Text("\(quote.changePercent, format: .number.precision(.fractionLength(2)).sign(strategy: .always(includingZero: false)))%")
        } icon: {
            Image(systemName: iconName)
        }
        .font(.caption.monospacedDigit())
        .foregroundStyle(tint)
    }

    private var iconName: String {
        switch quote.direction {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .flat: return "minus"
        }
    }

    private var tint: Color {
        switch quote.direction {
        case .up: return .green
        case .down: return .red
        case .flat: return .secondary
        }
    }
}

// MARK: - SymbolRowView

struct SymbolRowView: View {
    let stock: Stock
    let quote: Quote?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(stock.ticker)
                    .font(.headline)
                Text(stock.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let quote {
                VStack(alignment: .trailing, spacing: 2) {
                    PriceText(price: quote.price)
                    ChangeIndicator(quote: quote)
                }
            } else {
                Text("—")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
