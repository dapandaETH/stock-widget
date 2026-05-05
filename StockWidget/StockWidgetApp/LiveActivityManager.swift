import ActivityKit
import Foundation

class LiveActivityManager {
    static let shared = LiveActivityManager()

    var isActive: Bool { currentActivity != nil }

    private var currentActivity: Activity<StockAttributes>?
    private var timer: Timer?

    private func featuredIndex(for stocks: [StockQuote]) -> Int {
        let starred = WatchlistStore.shared.starredTicker
        return stocks.firstIndex(where: { $0.id == starred }) ?? 0
    }

    func start() async throws {
        let quotes = await NetworkService.shared.fetchQuotes(watchlist: WatchlistStore.shared.watchlist)
        guard !quotes.isEmpty else { return }

        let attributes = StockAttributes(watchlist: WatchlistStore.shared.watchlist)
        let contentState = StockContentState(stocks: quotes, featuredIndex: featuredIndex(for: quotes))

        currentActivity = try await Activity.request(
            attributes: attributes,
            contentState: contentState,
            pushType: nil
        )

        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { [weak self] in
                await self?.update()
            }
        }
    }

    func stop() async {
        timer?.invalidate()
        timer = nil

        await currentActivity?.end(dismissalPolicy: .immediate)
        currentActivity = nil
    }

    func update() async {
        guard let activity = currentActivity else { return }

        let quotes = await NetworkService.shared.fetchQuotes(watchlist: WatchlistStore.shared.watchlist)
        guard !quotes.isEmpty else { return }

        let newState = StockContentState(stocks: quotes, featuredIndex: featuredIndex(for: quotes))
        await activity.update(using: newState)
    }
}
