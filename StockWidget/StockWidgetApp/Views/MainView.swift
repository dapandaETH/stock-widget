import SwiftUI

struct MainView: View {
    @State private var watchlist: [String] = WatchlistStore.shared.watchlist
    @State private var prices: [String: StockQuote] = [:]
    @State private var isActive = false
    @State private var newTicker = ""
    @State private var starredTicker = WatchlistStore.shared.starredTicker
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        NavigationView {
            List {
                Section("Live Activity") {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(isActive ? "Active" : "Inactive")
                            .foregroundColor(isActive ? .green : .secondary)
                    }
                    if isActive {
                        Button("Stop", role: .destructive) {
                            Task { await stopLiveActivity() }
                        }
                    } else {
                        Button("Start") {
                            Task { await startLiveActivity() }
                        }
                        .foregroundColor(.green)
                    }
                }

                Section("Watchlist") {
                    ForEach(watchlist.indices, id: \.self) { index in
                        let ticker = watchlist[index]
                        HStack {
                            Button(action: { toggleStar(ticker) }) {
                                Image(systemName: starredTicker == ticker ? "star.fill" : "star")
                                    .foregroundColor(starredTicker == ticker ? .yellow : .gray)
                            }
                            .buttonStyle(.plain)
                            Text(WatchlistStore.shared.displayName(for: ticker))
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            if let quote = prices[ticker] {
                                Text(quote.priceString)
                                    .font(.subheadline.weight(.medium))
                                Text(quote.changeString)
                                    .font(.caption)
                                    .foregroundColor(quote.isPositive ? .green : .red)
                                    .frame(width: 55, alignment: .trailing)
                            } else {
                                Text("--")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteStock)
                    .onMove(perform: moveStock)
                    .deleteDisabled(watchlist.count <= 1)
                }

                Section("Add Stock") {
                    AddStockView(newTicker: $newTicker, onAdd: addStock)
                }

                Section {
                    Text("Add the Dynamic Island widget via the button above.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Stock Widget")
            .toolbar { EditButton() }
            .alert("Error", isPresented: $showError) {
                Button("OK") { }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
            .onAppear {
                watchlist = WatchlistStore.shared.watchlist
                starredTicker = WatchlistStore.shared.starredTicker
                isActive = LiveActivityManager.shared.isActive
                Task { await refreshPrices() }
            }
            .refreshable {
                await refreshPrices()
            }
        }
    }

    private func refreshPrices() async {
        let quotes = await NetworkService.shared.fetchQuotes(watchlist: watchlist)
        var map: [String: StockQuote] = [:]
        for quote in quotes {
            map[quote.id] = quote
        }
        prices = map
    }

    private func startLiveActivity() async {
        do {
            try await LiveActivityManager.shared.start()
            isActive = LiveActivityManager.shared.isActive
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    private func stopLiveActivity() async {
        await LiveActivityManager.shared.stop()
        isActive = false
    }

    private func toggleStar(_ ticker: String) {
        WatchlistStore.shared.star(ticker)
        starredTicker = ticker
        if LiveActivityManager.shared.isActive {
            Task { await LiveActivityManager.shared.update() }
        }
    }

    private func moveStock(from source: IndexSet, to destination: Int) {
        WatchlistStore.shared.move(from: source, to: destination)
        watchlist = WatchlistStore.shared.watchlist
    }

    private func deleteStock(at offsets: IndexSet) {
        guard watchlist.count > 1 else { return }
        for index in offsets.sorted(by: >) {
            WatchlistStore.shared.remove(at: index)
        }
        watchlist = WatchlistStore.shared.watchlist
        prices = prices.filter { watchlist.contains($0.key) }
        if watchlist.isEmpty {
            Task { await stopLiveActivity() }
        }
    }

    private func addStock() {
        let ticker = newTicker.trimmingCharacters(in: .whitespaces).uppercased()
        guard !ticker.isEmpty else { return }

        Task {
            let quotes = await NetworkService.shared.fetchQuotes(watchlist: [ticker])
            if let quote = quotes.first, quote.price > 0 {
                WatchlistStore.shared.add(ticker)
                watchlist = WatchlistStore.shared.watchlist
                prices[ticker] = quote
                newTicker = ""
                if LiveActivityManager.shared.isActive {
                    await LiveActivityManager.shared.update()
                }
            } else {
                errorMessage = "Invalid ticker or no price data available."
                showError = true
            }
        }
    }
}
