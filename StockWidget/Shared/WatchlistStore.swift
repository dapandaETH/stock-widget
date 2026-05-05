import Foundation

class WatchlistStore {
    static let shared = WatchlistStore()
    static let defaultWatchlist: [String] = ["SNDK", "BTC-USD", "ETH-USD"]

    private let defaults = UserDefaults(suiteName: "group.com.9K7KS4YY22.StockWidgetApp.shared")!
    private let watchlistKey = "watchlist"
    private let starredKey = "starredTicker"

    var watchlist: [String] {
        get { defaults.stringArray(forKey: watchlistKey) ?? Self.defaultWatchlist }
        set { defaults.set(newValue, forKey: watchlistKey) }
    }

    var starredTicker: String {
        get { defaults.string(forKey: starredKey) ?? watchlist.first ?? "" }
        set { defaults.set(newValue, forKey: starredKey) }
    }

    private init() {
        if defaults.stringArray(forKey: watchlistKey) == nil {
            watchlist = Self.defaultWatchlist
        }
        if defaults.string(forKey: starredKey) == nil {
            starredTicker = watchlist.first ?? ""
        }
    }

    func star(_ ticker: String) {
        guard watchlist.contains(ticker) else { return }
        starredTicker = ticker
    }

    func add(_ ticker: String) {
        var list = watchlist
        list.append(ticker)
        watchlist = list
    }

    func remove(at index: Int) {
        var list = watchlist
        guard list.indices.contains(index) else { return }
        let removed = list[index]
        list.remove(at: index)
        watchlist = list
        if removed == starredTicker, let first = list.first {
            starredTicker = first
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        var list = watchlist
        list.move(fromOffsets: source, toOffset: destination)
        watchlist = list
    }

    func displayName(for ticker: String) -> String {
        if ticker.hasSuffix("-USD") {
            return String(ticker.dropLast(4))
        }
        return ticker
    }
}
