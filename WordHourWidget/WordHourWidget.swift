import WidgetKit
import SwiftUI

struct WordTimelineEntry: TimelineEntry {
    let date: Date
    let word: WordEntry
    let language: WordLanguage
    let backgroundID: String
    let photo: UIImage?
    let dim: Double
}

struct WordProvider: TimelineProvider {
    func placeholder(in context: Context) -> WordTimelineEntry {
        WordTimelineEntry(
            date: .now,
            word: .fallback,
            language: .english,
            backgroundID: BackgroundPreset.defaultID,
            photo: nil,
            dim: 0.25
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WordTimelineEntry) -> Void) {
        completion(makeEntries(hours: 1, context: context).first ?? placeholder(in: context))
    }

    /// One entry per hour for the next 24 hours, then WidgetKit asks again.
    func getTimeline(in context: Context, completion: @escaping (Timeline<WordTimelineEntry>) -> Void) {
        completion(Timeline(entries: makeEntries(hours: 24, context: context), policy: .atEnd))
    }

    private func makeEntries(hours: Int, context: Context) -> [WordTimelineEntry] {
        let settings = WordSettings.load()
        let list = WordBank.words(for: settings.language)
        let photo = widgetPhoto(settings: settings, context: context)
        let start = WordBank.startOfHour(for: .now)

        return (0..<hours).compactMap { offset in
            guard let date = Calendar.current.date(byAdding: .hour, value: offset, to: start) else { return nil }
            return WordTimelineEntry(
                date: date,
                word: WordBank.word(for: date, in: list),
                language: settings.language,
                backgroundID: settings.backgroundID,
                photo: photo,
                dim: settings.dim
            )
        }
    }

    private func widgetPhoto(settings: WordSettings, context: Context) -> UIImage? {
        guard settings.backgroundID == BackgroundPreset.photoID else { return nil }
        switch context.family {
        case .accessoryInline, .accessoryRectangular, .accessoryCircular:
            return nil
        default:
            // Cropped to the widget's own size so it stays under WidgetKit's image limit.
            return AppGroup.loadBackgroundImage()?.aspectFilled(to: context.displaySize, scale: 2)
        }
    }
}

struct WordHourWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WordTimelineEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("\(entry.word.word) · \(entry.word.meaning)")
                .containerBackground(for: .widget) { Color.clear }

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.word.word)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .widgetAccentable()
                Text(entry.word.meaning)
                    .font(.caption)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(for: .widget) { Color.clear }

        case .systemSmall:
            card(.small)

        case .systemMedium:
            card(.medium)

        default:
            card(.large)
        }
    }

    private func card(_ style: WordCardStyle) -> some View {
        WordTextView(
            word: entry.word,
            language: entry.language,
            style: style,
            nextChange: WordBank.nextHour(after: entry.date)
        )
        .containerBackground(for: .widget) {
            WordBackgroundView(backgroundID: entry.backgroundID, photo: entry.photo, dim: entry.dim)
        }
    }
}

struct WordHourWidget: Widget {
    let kind = "WordHourWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WordProvider()) { entry in
            WordHourWidgetView(entry: entry)
        }
        .configurationDisplayName("Word of the Hour")
        .description("A new word every hour on the background you choose.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
            .accessoryRectangular, .accessoryInline,
        ])
    }
}

@main
struct WordHourWidgetBundle: WidgetBundle {
    var body: some Widget {
        WordHourWidget()
    }
}
