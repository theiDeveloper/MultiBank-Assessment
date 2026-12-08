//
//  MultiBank_AssessmentApp.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import SwiftUI

// MARK: - MultiBank_AssessmentApp

@main
struct MultiBank_AssessmentApp: App {
    @State private var store = Composition.makeMarketDataStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}

// MARK: - ContentView

struct ContentView: View {
    let store: MarketDataStore

    var body: some View {
        NavigationStack {
            SymbolListView(store: store)
        }
    }
}
