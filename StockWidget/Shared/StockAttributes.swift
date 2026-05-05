import Foundation
import ActivityKit

struct StockAttributes: ActivityAttributes {
    typealias ContentState = StockContentState

    var watchlist: [String]
}

struct StockContentState: Codable, Hashable {
    var stocks: [StockQuote]
    var featuredIndex: Int
}
