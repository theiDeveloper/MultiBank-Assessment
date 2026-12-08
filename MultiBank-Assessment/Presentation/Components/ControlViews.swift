//
//  ControlViews.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import SwiftUI

// MARK: - ConnectionStatusView

struct ConnectionStatusView: View {
    let state: ConnectionState

    var body: some View {
        Label {
            Text(state == .connected ? "Connected" : "Disconnected")
        } icon: {
            Image(systemName: "circle.fill")
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(state == .connected ? Color.green : Color.red)
    }
}

// MARK: - FeedToggleButton

struct FeedToggleButton: View {
    let isConnected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(
                isConnected ? "Stop Price Feed" : "Start Price Feed",
                systemImage: isConnected ? "stop.fill" : "play.fill"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(isConnected ? .red : .green)
    }
}

// MARK: - SortOrderPicker

struct SortOrderPicker: View {
    @Binding var selection: SortOrder

    var body: some View {
        Picker("Sort by", selection: $selection) {
            ForEach(SortOrder.allCases, id: \.self) { order in
                Text(order.title).tag(order)
            }
        }
        .pickerStyle(.segmented)
    }
}

// MARK: - SortOrder + Title

extension SortOrder {
    var title: String {
        switch self {
        case .alphabetical: return "Name"
        case .price: return "Price"
        case .priceChange: return "Price Change"
        }
    }
}

// MARK: - FeedHeaderView

struct FeedHeaderView: View {
    let state: ConnectionState
    let isConnected: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                ConnectionStatusView(state: state)
                Spacer()
            }
            FeedToggleButton(isConnected: isConnected, action: onToggle)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }
}
