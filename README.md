# MultiBank Assessment: Real-Time Stock Price Tracker

SwiftUI app (MVVM) that streams random price ticks through `wss://ws.postman-echo.com/raw`. Each tick is echoed back, decoded, and shown on the list and detail screens.

## Layers

```
MultiBank-Assessment/
├── MultiBank_AssessmentApp.swift   App entry point and root view
├── App/Composition.swift           Composition root: wires the feed and the store
├── Domain/                         Pure Swift, no UI or network
│   ├── Models.swift                Stock + catalog, Quote, SortOrder
│   └── PriceFeeding.swift          FeedEvent, ConnectionState, PriceFeeding protocol
├── Data/
│   ├── WebSocketConnection.swift   Socket seam + URLSession implementation
│   └── WebSocketPriceFeed.swift    Feed, wire message, random tick generator
└── Presentation/
    ├── Store/MarketDataStore.swift      Shared observable state (quotes, connection)
    ├── Components/PriceViews.swift      PriceText, ChangeIndicator, SymbolRowView
    ├── Components/ControlViews.swift    ConnectionStatusView, FeedToggleButton, SortOrderPicker
    ├── SymbolList/                      SymbolListView + SymbolListViewModel
    └── SymbolDetail/                    SymbolDetailView + SymbolDetailViewModel
```

Dependencies point inward: Presentation → Domain ← Data. Only `App/Composition.swift` names concrete types.

## Tests

`MultiBank-AssessmentTests/` mirrors the layers. Nothing touches the network.

- **Domain/DomainTests.swift:** quote maths, sort order, catalog.
- **Data/:** wire format and random walk; feed lifecycle (echo, stop, dropped connection) through `MockWebSocketConnection`.
- **Presentation/ViewModelTests.swift:** store, list and detail view models against `MockPriceFeed`.

Run with `⌘U` in Xcode, or:

```sh
xcodebuild test -project MultiBank-Assessment.xcodeproj -scheme MultiBank-Assessment \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
