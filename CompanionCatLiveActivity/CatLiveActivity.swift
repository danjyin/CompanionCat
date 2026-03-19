import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Attributes

struct CatLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var catName: String
        var mood: String
        var moodEmoji: String
        var statusLine: String
        var hunger: Int
        var attention: Int
    }

    var catName: String
}

// MARK: - Live Activity Widget

struct CatLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CatLiveActivityAttributes.self) { context in
            // Lock Screen / Banner
            HStack(spacing: 12) {
                Text(context.state.moodEmoji)
                    .font(.system(size: 36))

                VStack(alignment: .leading, spacing: 3) {
                    Text(context.state.catName)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)

                    Text(context.state.statusLine)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                VStack(spacing: 4) {
                    miniBar(value: context.state.hunger, color: .orange, icon: "🍽")
                    miniBar(value: context.state.attention, color: .pink, icon: "💙")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .activityBackgroundTint(Color(red: 0.97, green: 0.95, blue: 0.98))
            .activitySystemActionForegroundColor(.purple)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.moodEmoji)
                        .font(.system(size: 30))
                        .padding(.leading, 8)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(context.state.catName)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                        Text(context.state.mood)
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(.trailing, 8)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.statusLine)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .italic()
                        .padding(.bottom, 4)
                }

            } compactLeading: {
                Text(context.state.moodEmoji)
                    .font(.system(size: 16))
            } compactTrailing: {
                Text(context.state.catName)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .lineLimit(1)
            } minimal: {
                Text(context.state.moodEmoji)
                    .font(.system(size: 16))
            }
            .widgetURL(URL(string: "companioncat://home"))
            .keylineTint(.purple)
        }
    }

    private func miniBar(value: Int, color: Color, icon: String) -> some View {
        HStack(spacing: 3) {
            Text(icon).font(.system(size: 10))
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 4)
                RoundedRectangle(cornerRadius: 2)
                    .fill(value < 30 ? Color.orange : color.opacity(0.6))
                    .frame(width: 40 * Double(value) / 100.0, height: 4)
            }
        }
    }
}

// MARK: - Live Activity Manager (in main app)

/// Call from within the main app to start/update/end a Live Activity.
final class CatLiveActivityManager {
    static let shared = CatLiveActivityManager()
    private var currentActivity: Activity<CatLiveActivityAttributes>?
    private init() {}

    func start(catName: String, mood: String, moodEmoji: String, statusLine: String, hunger: Int, attention: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = CatLiveActivityAttributes(catName: catName)
        let contentState = CatLiveActivityAttributes.ContentState(
            catName: catName,
            mood: mood,
            moodEmoji: moodEmoji,
            statusLine: statusLine,
            hunger: hunger,
            attention: attention
        )

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: contentState, staleDate: Date().addingTimeInterval(3600)),
                pushType: nil
            )
        } catch {
            // Live Activities not supported or denied
        }
    }

    func update(mood: String, moodEmoji: String, statusLine: String, hunger: Int, attention: Int) async {
        guard let activity = currentActivity else { return }
        let newState = CatLiveActivityAttributes.ContentState(
            catName: activity.attributes.catName,
            mood: mood,
            moodEmoji: moodEmoji,
            statusLine: statusLine,
            hunger: hunger,
            attention: attention
        )
        await activity.update(.init(state: newState, staleDate: Date().addingTimeInterval(3600)))
    }

    func end() async {
        await currentActivity?.end(nil, dismissalPolicy: .immediate)
        currentActivity = nil
    }
}
