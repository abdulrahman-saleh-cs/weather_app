import SwiftUI
import WidgetKit

private let appGroupId = "group.com.abdulrahman.daycast"

struct WeatherEntry: TimelineEntry {
    let date: Date
    let city: String
    let temp: String
    let condition: String
    let updated: String
    let isRtl: Bool

    static func load() -> WeatherEntry {
        let data = UserDefaults(suiteName: appGroupId)
        return WeatherEntry(
            date: Date(),
            city: data?.string(forKey: "city") ?? "Daycast",
            temp: data?.string(forKey: "temp") ?? "--",
            condition: data?.string(forKey: "condition") ?? "Open the app",
            updated: data?.string(forKey: "updated") ?? "",
            isRtl: data?.string(forKey: "rtl") == "true"
        )
    }
}

struct WeatherProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry { .load() }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        completion(.load())
    }

    // The app asks for a reload when it has new weather.
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        completion(Timeline(entries: [.load()], policy: .never))
    }
}

struct WeatherWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherEntry

    private var isLockScreen: Bool { family == .accessoryRectangular }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.city).font(.headline).lineLimit(1)
            Text(entry.temp).font(.system(size: isLockScreen ? 22 : 44, weight: .semibold))
            Text(entry.condition).font(.caption).lineLimit(1)
            if !isLockScreen && !entry.updated.isEmpty {
                Text(entry.updated).font(.caption2).opacity(0.7)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .environment(\.layoutDirection, entry.isRtl ? .rightToLeft : .leftToRight)
        .containerBackground(for: .widget) {
            Color(red: 0.25, green: 0.44, blue: 0.71)
        }
    }
}

struct DaycastWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DaycastWidget", provider: WeatherProvider()) { entry in
            WeatherWidgetView(entry: entry)
        }
        .configurationDisplayName("Daycast")
        .description("Weather of your selected city")
        .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}

@main
struct DaycastWidgetBundle: WidgetBundle {
    var body: some Widget {
        DaycastWidget()
    }
}
