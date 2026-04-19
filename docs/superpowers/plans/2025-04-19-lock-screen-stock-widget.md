# Stock Lock Screen Widget Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a rectangular iOS lock screen widget showing real-time prices for SNDK, BTC, and ETH from Yahoo Finance, refreshing every 30 seconds.

**Architecture:** Minimal SwiftUI host app + WidgetKit extension. TimelineProvider fetches 3 tickers in parallel from Yahoo Finance v8 API, returns entries spaced 30 seconds apart.

**Tech Stack:** Swift, SwiftUI, WidgetKit, URLSession (async/await), XcodeGen

---

## File Structure

```
StockWidget/
├── project.yml                          # XcodeGen project definition
├── StockWidgetApp/
│   ├── StockWidgetApp.swift             # Host app entry point
│   └── Assets.xcassets/                 # App assets (empty)
├── StockWidgetExtension/
│   ├── StockWidgetExtension.swift       # Widget + TimelineProvider
│   ├── NetworkService.swift             # Yahoo Finance API client
│   ├── StockQuote.swift                 # Data model
│   └── Assets.xcassets/                 # Widget assets (empty)
```

---

### Task 1: Create XcodeGen project file

**Files:**
- Create: `StockWidget/project.yml`

- [ ] **Step 1: Write project.yml**

```yaml
name: StockWidget
options:
  bundleIdPrefix: com.user
targets:
  StockWidgetApp:
    type: application
    platform: iOS
    deploymentTarget: "16.0"
    sources:
      - StockWidgetApp
    settings:
      INFOPLIST_FILE: StockWidgetApp/Info.plist
    dependencies:
      - target: StockWidgetExtension

  StockWidgetExtension:
    type: app-extension
    platform: iOS
    deploymentTarget: "16.0"
    sources:
      - StockWidgetExtension
    settings:
      INFOPLIST_FILE: StockWidgetExtension/Info.plist
      PRODUCT_BUNDLE_IDENTIFIER: com.user.StockWidget.extension
    entitlements:
      properties:
        com.apple.security.application-groups:
          - group.com.user.StockWidget
```

- [ ] **Step 2: Create directory structure**

```bash
mkdir -p StockWidget/StockWidgetApp/Assets.xcassets/AppIcon.appiconset
mkdir -p StockWidget/StockWidgetExtension/Assets.xcassets
```

- [ ] **Step 3: Write app Info.plist**

Create `StockWidget/StockWidgetApp/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    <key>CFBundlePackageType</key>
    <string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
    </dict>
    <key>UILaunchScreen</key>
    <dict/>
</dict>
</plist>
```

- [ ] **Step 4: Write widget extension Info.plist**

Create `StockWidget/StockWidgetExtension/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>StockWidget</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    <key>CFBundlePackageType</key>
    <string>$(PRODUCT_BUNDLE_PACKAGE_TYPE)</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.widgetkit-extension</string>
    </dict>
</dict>
</plist>
```

- [ ] **Step 5: Generate Xcode project**

```bash
cd StockWidget && xcodegen generate
```

Expected: `StockWidget.xcodeproj` created successfully.

---

### Task 2: Create data model

**Files:**
- Create: `StockWidget/StockWidgetExtension/StockQuote.swift`

- [ ] **Step 1: Write StockQuote model**

```swift
import Foundation

struct StockQuote: Identifiable {
    let id: String          // ticker symbol: "SNDK", "BTC-USD", "ETH-USD"
    let displayName: String // display name: "SNDK", "BTC", "ETH"
    let price: Double
    let changePercent: Double

    static let watchlist: [(id: String, displayName: String)] = [
        ("SNDK", "SNDK"),
        ("BTC-USD", "BTC"),
        ("ETH-USD", "ETH")
    ]

    static let placeholder = StockQuote(
        id: "---",
        displayName: "---",
        price: 0,
        changePercent: 0
    )

    var priceString: String {
        if price >= 1000 {
            return String(format: "$%.0f", price)
        } else if price >= 1 {
            return String(format: "$%.2f", price)
        } else {
            return String(format: "$%.4f", price)
        }
    }

    var changeString: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }

    var isPositive: Bool { changePercent >= 0 }
}
```

- [ ] **Step 2: Verify file compiles**

No build available yet — file will be verified in Task 5.

---

### Task 3: Create network service

**Files:**
- Create: `StockWidget/StockWidgetExtension/NetworkService.swift`

- [ ] **Step 1: Write NetworkService**

```swift
import Foundation

actor NetworkService {
    static let shared = NetworkService()

    private let baseURL = "https://query1.finance.yahoo.com/v8/finance/chart"
    private var cache: [String: (quote: StockQuote, timestamp: Date)] = [:]
    private let cacheDuration: TimeInterval = 25

    func fetchQuotes() async -> [StockQuote] {
        await withTaskGroup(of: StockQuote?.self) { group in
            for item in StockQuote.watchlist {
                group.addTask {
                    await self.fetchQuote(ticker: item.id, displayName: item.displayName)
                }
            }

            var results: [StockQuote] = []
            for await quote in group {
                if let quote {
                    results.append(quote)
                }
            }
            return results.sorted { $0.displayName < $1.displayName }
        }
    }

    private func fetchQuote(ticker: String, displayName: String) async -> StockQuote? {
        if let cached = cache[ticker],
           Date().timeIntervalSince(cached.timestamp) < cacheDuration {
            return cached.quote
        }

        guard let url = URL(string: "\(baseURL)/\(ticker)") else { return nil }

        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let quote = try parseQuote(data: data, ticker: ticker, displayName: displayName)
            cache[ticker] = (quote, Date())
            return quote
        } catch {
            print("Failed to fetch \(ticker): \(error)")
            return cache[ticker]?.quote ?? StockQuote(
                id: ticker,
                displayName: displayName,
                price: 0,
                changePercent: 0
            )
        }
    }

    private func parseQuote(data: Data, ticker: String, displayName: String) throws -> StockQuote {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let chart = json["chart"] as? [String: Any],
              let result = (chart["result"] as? [Any])?.first as? [String: Any],
              let meta = result["meta"] as? [String: Any] else {
            throw URLError(.cannotParseResponse)
        }

        let price = meta["regularMarketPrice"] as? Double ?? 0
        let previousClose = meta["chartPreviousClose"] as? Double ?? meta["previousClose"] as? Double ?? price
        let changePercent = previousClose > 0 ? ((price - previousClose) / previousClose) * 100 : 0

        return StockQuote(
            id: ticker,
            displayName: displayName,
            price: price,
            changePercent: changePercent
        )
    }
}
```

- [ ] **Step 2: Verify file compiles**

No build available yet — file will be verified in Task 5.

---

### Task 4: Create widget and timeline provider

**Files:**
- Create: `StockWidget/StockWidgetExtension/StockWidgetExtension.swift`

- [ ] **Step 1: Write widget definition and provider**

```swift
import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    let service = NetworkService.shared

    func placeholder(in context: Context) -> StockEntry {
        StockEntry(date: Date(), quotes: [
            .placeholder, .placeholder, .placeholder
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (StockEntry) -> Void) {
        Task {
            let quotes = await service.fetchQuotes()
            let entry = StockEntry(
                date: Date(),
                quotes: quotes.isEmpty ? [.placeholder, .placeholder, .placeholder] : quotes
            )
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StockEntry>) -> Void) {
        Task {
            let quotes = await service.fetchQuotes()
            let now = Date()
            let entries: [StockEntry] = (0..<10).map { i in
                let entryDate = Calendar.current.date(byAdding: .second, value: i * 30, to: now)!
                return StockEntry(
                    date: entryDate,
                    quotes: quotes.isEmpty ? [.placeholder, .placeholder, .placeholder] : quotes
                )
            }
            let reloadDate = Calendar.current.date(byAdding: .second, value: 300, to: now)!
            let timeline = Timeline(entries: entries, policy: .after(reloadDate))
            completion(timeline)
        }
    }
}

struct StockEntry: TimelineEntry {
    let date: Date
    let quotes: [StockQuote]
}

struct StockWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 6) {
            ForEach(entry.quotes) { quote in
                HStack {
                    Text(quote.displayName)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .frame(width: 40, alignment: .leading)
                    Spacer()
                    Text(quote.priceString)
                        .font(.caption)
                        .fontWeight(.medium)
                    Spacer()
                    Text(quote.changeString)
                        .font(.caption2)
                        .foregroundColor(quote.isPositive ? .green : .red)
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

struct StockWidget: Widget {
    let kind: String = "StockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            StockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Stock Prices")
        .description("Track SNDK, BTC, and ETH prices.")
        .supportedFamilies([.accessoryRectangular])
    }
}
```

- [ ] **Step 2: Write widget bundle**

Create `StockWidget/StockWidgetExtension/StockWidgetBundle.swift`:

```swift
import WidgetKit
import SwiftUI

@main
struct StockWidgetBundle: WidgetBundle {
    var body: some Widget {
        StockWidget()
    }
}
```

- [ ] **Step 3: Verify files compile**

No build available yet — file will be verified in Task 5.

---

### Task 5: Create host app and build

**Files:**
- Create: `StockWidget/StockWidgetApp/StockWidgetApp.swift`

- [ ] **Step 1: Write host app entry point**

```swift
import SwiftUI

@main
struct StockWidgetApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 12) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)
                Text("Stock Widget")
                    .font(.title2.bold())
                Text("Add the widget to your lock screen.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
}
```

- [ ] **Step 2: Create asset catalog stubs**

```bash
echo '{"info":{"version":1,"author":"xcode"}}' > StockWidget/StockWidgetApp/Assets.xcassets/Contents.json
echo '{"info":{"version":1,"author":"xcode"}}' > StockWidget/StockWidgetExtension/Assets.xcassets/Contents.json
```

- [ ] **Step 3: Build the project**

```bash
cd StockWidget && xcodebuild -project StockWidget.xcodeproj -scheme StockWidgetApp -destination 'generic/platform=iOS' build
```

Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 4: Fix any build errors**

If the build fails, read the error output and fix the relevant file. Common issues:
- Missing imports
- Type mismatches between model and view
- WidgetKit availability annotations

---

### Task 6: Manual testing checklist

- [ ] **Step 1: Open project in Xcode**

```bash
open StockWidget/StockWidget.xcodeproj
```

- [ ] **Step 2: Run on simulator**

1. Select iPhone 15 simulator
2. Run the app target (StockWidgetApp)
3. Verify the app launches and shows the placeholder UI

- [ ] **Step 3: Test widget on simulator**

1. Long press home screen → tap "+" → search "Stock Widget"
2. Add the rectangular widget
3. Verify prices appear (may show placeholders if network blocked)
4. Wait 30 seconds and check if data refreshes

- [ ] **Step 4: Test lock screen widget**

1. Long press lock screen → Customize → tap widget area
2. Find "Stock Widget" in the list
3. Add it to the rectangular slot
4. Verify it displays correctly on the lock screen
