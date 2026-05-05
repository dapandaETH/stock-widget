import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    let service = NetworkService.shared
    let store = WatchlistStore.shared

    func placeholder(in context: Context) -> StockEntry {
        let count = store.watchlist.count
        return StockEntry(date: Date(), quotes: Array(repeating: .placeholder, count: count))
    }

    func getSnapshot(in context: Context, completion: @escaping (StockEntry) -> Void) {
        Task {
            let quotes = await service.fetchQuotes(watchlist: store.watchlist)
            let entry = StockEntry(
                date: Date(),
                quotes: quotes.isEmpty ? Array(repeating: .placeholder, count: store.watchlist.count) : quotes
            )
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StockEntry>) -> Void) {
        Task {
            let quotes = await service.fetchQuotes(watchlist: store.watchlist)
            let now = Date()
            let entries: [StockEntry] = (0..<10).map { i in
                let entryDate = Calendar.current.date(byAdding: .second, value: i * 30, to: now)!
                return StockEntry(
                    date: entryDate,
                    quotes: quotes.isEmpty ? Array(repeating: .placeholder, count: store.watchlist.count) : quotes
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
        .description("Track your stock prices.")
        .supportedFamilies([.accessoryRectangular])
    }
}
