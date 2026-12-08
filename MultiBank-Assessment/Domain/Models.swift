//
//  Models.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

// MARK: - Stock

nonisolated struct Stock: Identifiable, Hashable, Sendable {
    let ticker: String
    let name: String
    let summary: String

    var id: String { ticker }
}

// MARK: - StockCatalog

nonisolated enum StockCatalog {
    static let all: [Stock] = [
        Stock(ticker: "AAPL", name: "Apple", summary: "iPhone, Mac and services."),
        Stock(ticker: "GOOG", name: "Alphabet", summary: "Google search, ads and cloud."),
        Stock(ticker: "TSLA", name: "Tesla", summary: "Electric vehicles and energy."),
        Stock(ticker: "AMZN", name: "Amazon", summary: "E-commerce and AWS cloud."),
        Stock(ticker: "MSFT", name: "Microsoft", summary: "Windows, Office and Azure."),
        Stock(ticker: "NVDA", name: "NVIDIA", summary: "GPUs for gaming and AI."),
        Stock(ticker: "META", name: "Meta", summary: "Facebook, Instagram and WhatsApp."),
        Stock(ticker: "NFLX", name: "Netflix", summary: "Subscription video streaming."),
        Stock(ticker: "AMD", name: "AMD", summary: "CPUs and GPUs."),
        Stock(ticker: "INTC", name: "Intel", summary: "Processors and chip manufacturing."),
        Stock(ticker: "ORCL", name: "Oracle", summary: "Databases and cloud software."),
        Stock(ticker: "CRM", name: "Salesforce", summary: "Customer relationship software."),
        Stock(ticker: "ADBE", name: "Adobe", summary: "Photoshop, Acrobat and creative tools."),
        Stock(ticker: "IBM", name: "IBM", summary: "Hybrid cloud and consulting."),
        Stock(ticker: "CSCO", name: "Cisco", summary: "Networking and security gear."),
        Stock(ticker: "QCOM", name: "Qualcomm", summary: "Mobile chips and modems."),
        Stock(ticker: "AVGO", name: "Broadcom", summary: "Semiconductors and infrastructure software."),
        Stock(ticker: "PYPL", name: "PayPal", summary: "Digital payments."),
        Stock(ticker: "UBER", name: "Uber", summary: "Ride-hailing and delivery."),
        Stock(ticker: "SHOP", name: "Shopify", summary: "Storefront platform for merchants."),
        Stock(ticker: "SNAP", name: "Snap", summary: "Snapchat messaging app."),
        Stock(ticker: "SPOT", name: "Spotify", summary: "Music and podcast streaming."),
        Stock(ticker: "DIS", name: "Disney", summary: "Studios, streaming and theme parks."),
        Stock(ticker: "KO", name: "Coca-Cola", summary: "Soft drinks and beverages."),
        Stock(ticker: "JPM", name: "JPMorgan Chase", summary: "Banking and financial services."),
    ]
}

// MARK: - Quote

nonisolated struct Quote: Equatable, Sendable {
    let price: Double
    let openingPrice: Double

    var change: Double { price - openingPrice }

    var changePercent: Double {
        guard openingPrice != 0 else { return 0 }
        return change / openingPrice * 100
    }

    var direction: PriceDirection {
        if change > 0 { return .up }
        if change < 0 { return .down }
        return .flat
    }
}

// MARK: - PriceDirection

nonisolated enum PriceDirection: Equatable, Sendable {
    case up
    case down
    case flat
}

// MARK: - SortOrder

nonisolated enum SortOrder: CaseIterable, Sendable {
    case alphabetical
    case price
    case priceChange

    // Sorts by the selected value, highest first. Missing quotes go last.
    func sorted(_ stocks: [Stock], quotes: [String: Quote]) -> [Stock] {
        if self == .alphabetical {
            return stocks.sorted { $0.ticker < $1.ticker }
        }
        return stocks.sorted { lhs, rhs in
            let leftQuote = quotes[lhs.ticker]
            let rightQuote = quotes[rhs.ticker]
            switch (leftQuote, rightQuote) {
            case let (left?, right?):
                let leftValue = value(for: left)
                let rightValue = value(for: right)
                if leftValue != rightValue { return leftValue > rightValue }
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                break
            }
            return lhs.ticker < rhs.ticker
        }
    }

    private func value(for quote: Quote) -> Double {
        switch self {
        case .price: return quote.price
        case .priceChange: return quote.changePercent
        case .alphabetical: return 0
        }
    }
}
