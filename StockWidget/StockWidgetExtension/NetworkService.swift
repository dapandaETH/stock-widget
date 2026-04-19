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
