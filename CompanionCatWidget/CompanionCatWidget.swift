import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct CatWidgetEntry: TimelineEntry {
    let date: Date
    let catName: String
    let mood: String
    let moodEmoji: String
    let hunger: Int
    let hygiene: Int
    let attention: Int
    let energy: Int
    let bondLevel: String
    let widgetLine: String

    static var placeholder: CatWidgetEntry {
        CatWidgetEntry(
            date: Date(),
            catName: "Luna",
            mood: "Content",
            moodEmoji: "😌",
            hunger: 70,
            hygiene: 80,
            attention: 65,
            energy: 75,
            bondLevel: "Familiar",
            widgetLine: "I'm waiting by the window."
        )
    }
}

// MARK: - Provider

struct CatWidgetProvider: TimelineProvider {
    private let appGroupID = "group.com.yourcompany.companioncat"

    func placeholder(in context: Context) -> CatWidgetEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (CatWidgetEntry) -> Void) {
        completion(loadEntry() ?? .placeholder)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatWidgetEntry>) -> Void) {
        let entry = loadEntry() ?? .placeholder
        // Refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> CatWidgetEntry? {
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = defaults.data(forKey: "widgetSnapshot"),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) else {
            return nil
        }
        return CatWidgetEntry(
            date: snapshot.updatedAt,
            catName: snapshot.catName,
            mood: snapshot.mood,
            moodEmoji: snapshot.moodEmoji,
            hunger: snapshot.hunger,
            hygiene: snapshot.hygiene,
            attention: snapshot.attention,
            energy: snapshot.energy,
            bondLevel: snapshot.bondLevel,
            widgetLine: snapshot.widgetLine
        )
    }
}

// Shared snapshot model (must be duplicated since widget is a separate target)
struct WidgetSnapshot: Codable {
    let catName: String
    let mood: String
    let moodEmoji: String
    let hunger: Int
    let hygiene: Int
    let attention: Int
    let energy: Int
    let bondLevel: String
    let widgetLine: String
    let updatedAt: Date
}

// MARK: - Small Widget View

struct SmallCatWidgetView: View {
    let entry: CatWidgetEntry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.97, green: 0.95, blue: 0.98), Color(red: 0.92, green: 0.88, blue: 0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 6) {
                Text(entry.moodEmoji)
                    .font(.system(size: 36))

                Text(entry.catName)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.4))

                Text(entry.widgetLine)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundColor(Color(red: 0.45, green: 0.42, blue: 0.50))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 8)
            }
        }
        .widgetURL(URL(string: "companioncat://home"))
    }
}

// MARK: - Medium Widget View

struct MediumCatWidgetView: View {
    let entry: CatWidgetEntry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.97, green: 0.95, blue: 0.98), Color(red: 0.92, green: 0.88, blue: 0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            HStack(spacing: 16) {
                // Cat side
                VStack(spacing: 6) {
                    Text(entry.moodEmoji)
                        .font(.system(size: 40))
                    Text(entry.catName)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.4))
                    Text(entry.mood)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(Color(red: 0.55, green: 0.44, blue: 0.72))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color(red: 0.55, green: 0.44, blue: 0.72).opacity(0.12))
                        .clipShape(Capsule())
                }
                .frame(width: 100)

                Divider().opacity(0.2)

                // Status side
                VStack(alignment: .leading, spacing: 8) {
                    Text(entry.widgetLine)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.4))
                        .italic()
                        .lineLimit(2)

                    Spacer()

                    VStack(alignment: .leading, spacing: 4) {
                        miniNeedBar(label: "🍽", value: entry.hunger)
                        miniNeedBar(label: "✨", value: entry.hygiene)
                        miniNeedBar(label: "💙", value: entry.attention)
                        miniNeedBar(label: "⚡", value: entry.energy)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
        }
        .widgetURL(URL(string: "companioncat://home"))
    }

    private func miniNeedBar(label: String, value: Int) -> some View {
        HStack(spacing: 4) {
            Text(label).font(.system(size: 10))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.4))
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(value < 30 ? Color.orange : Color(red: 0.55, green: 0.44, blue: 0.72).opacity(0.7))
                        .frame(width: geo.size.width * Double(value) / 100.0, height: 4)
                }
            }
            .frame(height: 4)
        }
    }
}

// MARK: - Widget Configuration

struct CompanionCatWidget: Widget {
    let kind: String = "CompanionCatWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatWidgetProvider()) { entry in
            SmallCatWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Companion Cat")
        .description("See how your cat is doing.")
        .supportedFamilies([.systemSmall])
    }
}

struct CompanionCatMediumWidget: Widget {
    let kind: String = "CompanionCatMediumWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatWidgetProvider()) { entry in
            MediumCatWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Companion Cat Status")
        .description("See your cat's mood and needs at a glance.")
        .supportedFamilies([.systemMedium])
    }
}

// MARK: - Widget Bundle

@main
struct CompanionCatWidgetBundle: WidgetBundle {
    var body: some Widget {
        CompanionCatWidget()
        CompanionCatMediumWidget()
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    CompanionCatWidget()
} timeline: {
    CatWidgetEntry.placeholder
}

#Preview(as: .systemMedium) {
    CompanionCatMediumWidget()
} timeline: {
    CatWidgetEntry.placeholder
}
