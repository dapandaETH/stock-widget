import WidgetKit
import SwiftUI

@main
struct StockWidgetBundle: WidgetBundle {
    var body: some Widget {
        StockWidget()
        StockAttributesLiveActivity()
    }
}
