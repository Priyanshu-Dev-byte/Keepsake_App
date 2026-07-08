import WidgetKit
import SwiftUI
import SwiftData

@main
struct MemoryCapsuleWidgetBundle: WidgetBundle {
    var body: some Widget {
        MemoryCapsuleMemoryWidget()
    }
}

struct MemoryCapsuleMemoryWidget: Widget {
    let kind: String = "MemoryCapsuleMemoryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MemoryTimelineProvider()) { entry in
            MemoryWidgetEntryView(entry: entry)
                .containerBackground(Color(red: 0.043, green: 0.047, blue: 0.118), for: .widget)
        }
        .configurationDisplayName("Memory of the Day")
        .description("Relive a memory from this day.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct MemoryTimelineEntry: TimelineEntry {
    let date: Date
    let capsuleName: String
    let emotionEmoji: String
    let emotionColorHex: String
    let memoryNote: String
    let hasPhoto: Bool
    let deepLinkURL: URL?
}

struct MemoryTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MemoryTimelineEntry {
        MemoryTimelineEntry(
            date: .now,
            capsuleName: "Graduation",
            emotionEmoji: "🌟",
            emotionColorHex: "#FFD700",
            memoryNote: "A moment worth keeping",
            hasPhoto: false,
            deepLinkURL: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (MemoryTimelineEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<MemoryTimelineEntry>) -> Void) {
        let placeholderEntry = placeholder(in: context)
        Task {
            let entry: MemoryTimelineEntry
            if let fetched = await fetchMemory() {
                entry = fetched
            } else {
                entry = placeholderEntry
            }
            let nextMidnight = Calendar.current.startOfDay(for: Date()).addingTimeInterval(86400)
            let timeline = Timeline(entries: [entry], policy: .after(nextMidnight))
            completion(timeline)
        }
    }

    @MainActor
    private func fetchMemory() -> MemoryTimelineEntry? {
        let container = TimeCapsule.makeSharedContainer()
        let context = container.mainContext
        let descriptor = FetchDescriptor<Memory>()
        do {
            let memories = try context.fetch(descriptor)
            guard !memories.isEmpty else { return nil }
            let chosenMemory = memories.randomElement()!
            let deepLinkURL = chosenMemory.capsule.map { URL(string: "memorycapsule://capsule/\($0.id.uuidString)")! }
            return MemoryTimelineEntry(
                date: .now,
                capsuleName: chosenMemory.capsuleName,
                emotionEmoji: chosenMemory.emotion.emoji,
                emotionColorHex: chosenMemory.emotion.hexValue,
                memoryNote: chosenMemory.notePreview,
                hasPhoto: chosenMemory.hasPhoto,
                deepLinkURL: deepLinkURL
            )
        } catch {
            return nil
        }
    }
}

struct MemoryWidgetEntryView: View {
    var entry: MemoryTimelineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(Color(hex: entry.emotionColorHex))
                    .frame(width: 12, height: 12)
                    .shadow(color: Color(hex: entry.emotionColorHex).opacity(0.6), radius: 4)
                Text(entry.emotionEmoji)
                    .font(.caption)
                Spacer()
            }

            Spacer()

            Text(entry.capsuleName)
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.6))

            Text(entry.memoryNote)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .padding(12)
        .widgetURL(entry.deepLinkURL)
    }
}
