import ActivityKit
import SwiftUI
import WidgetKit

struct StockAttributesLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: StockAttributes.self) { context in
            StockLockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ExpandedContentView(context: context)
                }
            } compactLeading: {
                CompactLeadingView(context: context)
            } compactTrailing: {
                CompactTrailingView(context: context)
            } minimal: {
                MinimalView(context: context)
            }
        }
    }
}

private struct CompactLeadingView: View {
    let context: ActivityViewContext<StockAttributes>

    var featured: StockQuote? {
        let state = context.state
        guard state.stocks.indices.contains(state.featuredIndex) else { return nil }
        return state.stocks[state.featuredIndex]
    }

    var body: some View {
        if let featured {
            Text(featured.displayName)
                .font(.caption.weight(.bold))
        }
    }
}

private struct CompactTrailingView: View {
    let context: ActivityViewContext<StockAttributes>

    var featured: StockQuote? {
        let state = context.state
        guard state.stocks.indices.contains(state.featuredIndex) else { return nil }
        return state.stocks[state.featuredIndex]
    }

    var body: some View {
        if let featured {
            HStack(spacing: 2) {
                Text(featured.priceString)
                    .font(.caption.weight(.medium))
                Text(featured.changeString)
                    .font(.caption2)
                    .foregroundColor(featured.isPositive ? .green : .red)
            }
        }
    }
}

private struct MinimalView: View {
    let context: ActivityViewContext<StockAttributes>

    var featured: StockQuote? {
        let state = context.state
        guard state.stocks.indices.contains(state.featuredIndex) else { return nil }
        return state.stocks[state.featuredIndex]
    }

    var body: some View {
        if let featured {
            Text("\(featured.displayName) \(featured.priceString)")
                .font(.caption2)
        }
    }
}

private struct ExpandedContentView: View {
    let context: ActivityViewContext<StockAttributes>

    var featured: StockQuote? {
        let state = context.state
        guard state.stocks.indices.contains(state.featuredIndex) else { return nil }
        return state.stocks[state.featuredIndex]
    }

    var others: [StockQuote] {
        let state = context.state
        return state.stocks.enumerated().filter { $0.offset != state.featuredIndex }.map { $0.element }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let featured {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(featured.displayName)
                            .font(.title2.weight(.bold))
                        Text(featured.priceString)
                            .font(.title.weight(.semibold))
                    }
                    Spacer()
                    Text(featured.changeString)
                        .font(.title3)
                        .foregroundColor(featured.isPositive ? .green : .red)
                }
            }

            if !others.isEmpty {
                Divider()
                ForEach(others) { stock in
                    HStack {
                        Text(stock.displayName)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(stock.priceString)
                            .font(.subheadline)
                        Text(stock.changeString)
                            .font(.caption)
                            .foregroundColor(stock.isPositive ? .green : .red)
                            .frame(width: 60, alignment: .trailing)
                    }
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

private struct StockLockScreenView: View {
    let context: ActivityViewContext<StockAttributes>

    var featured: StockQuote? {
        let state = context.state
        guard state.stocks.indices.contains(state.featuredIndex) else { return nil }
        return state.stocks[state.featuredIndex]
    }

    var body: some View {
        VStack(spacing: 8) {
            if let featured {
                HStack {
                    Text(featured.displayName)
                        .font(.headline)
                    Spacer()
                    Text(featured.priceString)
                        .font(.title.weight(.semibold))
                    Text(featured.changeString)
                        .font(.subheadline)
                        .foregroundColor(featured.isPositive ? .green : .red)
                }
            }
        }
        .padding()
    }
}
