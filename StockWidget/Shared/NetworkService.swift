import Foundation

actor NetworkService {
    static let shared = NetworkService()

    private let baseURL = "https://query1.finance.yahoo.com/v8/finance/chart"
    private var cache: [String: (quote: StockQuote, timestamp: Date)] = [:]
    private let cacheDuration: TimeInterval = 25

    func fetchQuotes(watchlist: [String]) async -> [StockQuote] {
        await withTaskGroup(of: (Int, StockQuote).self) { group in
            for (index, ticker) in watchlist.enumerated() {
                let displayName = WatchlistStore.shared.displayName(for: ticker)
                group.addTask { [index, ticker, displayName] in
                    let quote = await self.fetchQuote(ticker: ticker, displayName: displayName)
                    return (index, quote ?? StockQuote(id: ticker, displayName: displayName, price: 0, changePercent: 0))
                }
            }

            var results = [(Int, StockQuote)]()
            for await result in group {
                results.append(result)
            }
            return results.sorted { $0.0 < $1.0 }.map { $0.1 }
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
