# iOS Lock Screen Stock Price Widget — Design Spec

## Overview

A rectangular iOS lock screen widget displaying real-time prices for SNDK, BTC, and ETH, sourced from Yahoo Finance. Refreshes every 30 seconds.

## Target Platform

- iOS 16+ (lock screen widgets introduced in iOS 16)
- Native Swift + WidgetKit + SwiftUI

## Widget Format

- **Family:** `.accessoryRectangular`
- **Content:** 3 rows — ticker symbol, price, % change with color indicator
- **Style:** Lock screen native (system manages background/contrast)

## Architecture

```
StockWidget/
├── StockWidgetApp.swift          # Minimal host app (required by WidgetKit)
├── StockWidgetBundle.swift       # Widget bundle entry point
├── StockWidget.swift             # Widget definition + TimelineProvider
├── NetworkService.swift          # Yahoo Finance API client
├── Models/
│   └── StockQuote.swift          # Data model for stock quotes
└── Info.plist
```

## Data Source

- **API:** Yahoo Finance v8 chart endpoint
- **URL:** `https://query1.finance.yahoo.com/v8/finance/chart/{ticker}`
- **Tickers:** `SNDK`, `BTC-USD`, `ETH-USD` (crypto requires `-USD` suffix)
- **Response fields:** `regularMarketPrice`, `regularMarketChangePercent`
- **Networking:** `URLSession.shared` with async/await

## Timeline Strategy

- `getTimeline` fetches all 3 tickers in parallel
- Creates 10 entries spaced 30 seconds apart (covers 5 minutes)
- Policy: `.after(lastEntryDate)` — triggers refetch after entries expire
- On error: returns cached/placeholder data with `.after(now + 60)`

## Widget UI (SwiftUI)

- 3 rows in a `VStack`
- Each row: `HStack` with ticker (leading), price (center), change% (trailing)
- Positive change: green. Negative: red.
- Font: `.caption2` / `.caption` scaled for lock screen
- Uses `WidgetRenderingMode` to adapt to lock screen appearance

## Error Handling

- Network failure → show last known prices with "stale" indicator or dashes
- Invalid ticker → show "N/A" for that row
- All failed → show "Unavailable" placeholder

## App Target

- Minimal SwiftUI app with single "Widget installed" message
- No user configuration — tickers are hardcoded
- Bundle identifier: `com.user.StockWidget`
- App Group not required (no shared data with host app)
