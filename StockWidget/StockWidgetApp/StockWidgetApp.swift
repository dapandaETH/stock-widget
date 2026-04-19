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
