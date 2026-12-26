import WidgetKit
import SwiftUI
import AppIntents

private let bg = Color(red: 0.110, green: 0.110, blue: 0.118)          // Apple dark grey #1C1C1E
private let accent = Color(red: 0.749, green: 0.353, blue: 0.949)      // purple #BF5AF2
private let gray = Color(red: 0.922, green: 0.922, blue: 0.961).opacity(0.6)

struct CheckInIntent: AppIntent {
    static var title: LocalizedStringResource = "Check in"
    static var description = IntentDescription("Mark today's push-ups as done.")

    func perform() async throws -> some IntentResult {
        var days = Shared.done()
        days.insert(Shared.dayKey())
        Shared.save(days)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct PushupEntry: TimelineEntry {
    let date: Date
    let done: Set<String>
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> PushupEntry { PushupEntry(date: Date(), done: []) }

    func getSnapshot(in context: Context, completion: @escaping (PushupEntry) -> Void) {
        completion(PushupEntry(date: Date(), done: Shared.done()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PushupEntry>) -> Void) {
        let now = Date()
        let cal = Calendar.current
        let midnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(86400))
        completion(Timeline(entries: [PushupEntry(date: now, done: Shared.done())], policy: .after(midnight)))
    }
}

struct Month {
    let name: String
    let lead: Int
    let days: [Date]
    let todayIndex: Int
    init(_ now: Date) {
        var cal = Calendar.current
        cal.firstWeekday = 2
        let first = cal.date(from: cal.dateComponents([.year, .month], from: now)) ?? now
        let count = cal.range(of: .day, in: .month, for: first)?.count ?? 30
        days = (0..<count).compactMap { cal.date(byAdding: .day, value: $0, to: first) }
        lead = (cal.component(.weekday, from: first) + 5) % 7
        todayIndex = cal.component(.day, from: now) - 1
        let f = DateFormatter()
        f.dateFormat = "LLLL"
        name = f.string(from: now)
    }
}

struct MonthGrid: View {
    let entry: PushupEntry
    let month: Month
    let cell: CGFloat

    var body: some View {
        let rows = (month.lead + month.days.count + 6) / 7
        VStack(spacing: cell * 0.22) {
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: cell * 0.22) {
                    ForEach(0..<7, id: \.self) { c in
                        let i = r * 7 + c - month.lead
                        if i >= 0 && i < month.days.count {
                            let isDone = entry.done.contains(Shared.dayKey(month.days[i]))
                            Circle()
                                .fill(isDone ? accent : Color.white.opacity(0.12))
                                .overlay(Circle().stroke(Color.white, lineWidth: i == month.todayIndex ? 2 : 0))
                                .frame(width: cell, height: cell)
                        } else {
                            Color.clear.frame(width: cell, height: cell)
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(month.name): \(count) days done")
    }

    private var count: Int { month.days.filter { entry.done.contains(Shared.dayKey($0)) }.count }
}

struct PushupWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: PushupEntry

    var body: some View {
        let month = Month(entry.date)
        let doneN = month.days.filter { entry.done.contains(Shared.dayKey($0)) }.count
        let doneToday = entry.done.contains(Shared.dayKey(entry.date))
        let stats = VStack(alignment: .leading, spacing: 2) {
            Text(month.name).font(.system(size: 15)).foregroundStyle(gray).lineLimit(1)
            Text("\(doneN)").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
            Text(doneN == 1 ? "day done" : "days done").font(.system(size: 15)).foregroundStyle(gray).lineLimit(1)
        }
        let action = Group {
            if doneToday {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(accent).font(.system(size: 20))
                    Text("Done today").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
            } else {
                Button(intent: CheckInIntent()) {
                    Text("Check in").font(.system(size: 17, weight: .semibold)).foregroundStyle(bg)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(accent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        switch family {
        case .systemSmall:
            VStack(alignment: .leading, spacing: 0) { stats; Spacer(minLength: 8); action }
        case .systemMedium:
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 0) { stats; Spacer(minLength: 8); action }
                MonthGrid(entry: entry, month: month, cell: 17).frame(maxWidth: .infinity)
            }
        default:
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 16) {
                    stats
                    Spacer()
                    MonthGrid(entry: entry, month: month, cell: 24)
                }
                ProgressView(value: Double(doneN), total: Double(month.days.count)).tint(accent)
                HStack {
                    Text("\(doneN) of \(month.days.count) days").font(.system(size: 13)).foregroundStyle(gray)
                    Spacer()
                    let left = month.days.count - month.todayIndex - 1
                    Text("\(left) \(left == 1 ? "day" : "days") left").font(.system(size: 13)).foregroundStyle(gray)
                }
                Spacer(minLength: 0)
                action
            }
        }
    }
}

@main
struct PushupWidget: Widget {
    let kind = "PushupWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            PushupWidgetView(entry: entry)
                .containerBackground(bg, for: .widget)
        }
        .configurationDisplayName("Challenge 27")
        .description("This month's push-up check-ins and a button to check in today.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
