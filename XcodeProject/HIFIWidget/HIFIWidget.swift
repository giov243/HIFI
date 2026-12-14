import WidgetKit
import SwiftUI

struct HIFIEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct HIFITimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> HIFIEntry {
        HIFIEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (HIFIEntry) -> Void) {
        let snapshot = context.isPreview ? .placeholder : WidgetSnapshotStore.load()
        completion(HIFIEntry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HIFIEntry>) -> Void) {
        let snapshot = WidgetSnapshotStore.load()
        let entry = HIFIEntry(date: .now, snapshot: snapshot)
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct HIFIWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: HIFIEntry

    private let brandLavender = Color(red: 0.467, green: 0.498, blue: 0.788)

    var body: some View {
        switch family {
        case .systemSmall:
            smallHomeView
        case .systemMedium:
            mediumHomeView
        case .accessoryCircular:
            lockScreenCircularView
        case .accessoryRectangular:
            lockScreenRectangularView
        case .accessoryInline:
            lockScreenInlineView
        default:
            smallHomeView
        }
    }

    // MARK: - Home Screen Small

    private var smallHomeView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Journey")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(entry.snapshot.overallPercentage)%")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(brandLavender)
            }

            ProgressView(value: entry.snapshot.progressFraction)
                .tint(brandLavender)

            Spacer(minLength: 4)

            if let title = entry.snapshot.nextDeadlineTitle,
               let dueDate = entry.snapshot.nextDeadlineDueDate {
                VStack(alignment: .leading, spacing: 2) {
                    Text(WidgetSnapshot.relativeDueString(for: dueDate))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.orange)
                    Text(title)
                        .font(.footnote.weight(.semibold))
                        .lineLimit(2)
                }
            } else if let action = entry.snapshot.nextRecommendedAction {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Next step")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(action)
                        .font(.footnote.weight(.medium))
                        .lineLimit(2)
                }
            } else {
                Text("All steps complete")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.green)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // MARK: - Home Screen Medium

    private var mediumHomeView: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("HIFI!")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text("\(entry.snapshot.overallPercentage)%")
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(brandLavender)

                Text("\(entry.snapshot.completedSteps) of \(entry.snapshot.totalSteps) steps")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                ProgressView(value: entry.snapshot.progressFraction)
                    .tint(brandLavender)
            }
            .frame(maxWidth: 120, alignment: .leading)

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                if let title = entry.snapshot.nextDeadlineTitle,
                   let dueDate = entry.snapshot.nextDeadlineDueDate {
                    VStack(alignment: .leading, spacing: 2) {
                        Label(WidgetSnapshot.relativeDueString(for: dueDate), systemImage: "calendar.badge.clock")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.orange)
                        Text(title)
                            .font(.footnote.weight(.semibold))
                            .lineLimit(1)
                    }
                }

                if let action = entry.snapshot.nextRecommendedAction {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next recommended")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(action)
                            .font(.caption.weight(.medium))
                            .lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // MARK: - Lock Screen Widgets (Privacy-safe: never exposes personal document names)

    private var lockScreenCircularView: some View {
        Gauge(value: entry.snapshot.progressFraction) {
            Image(systemName: "checklist")
        } currentValueLabel: {
            Text("\(entry.snapshot.overallPercentage)%")
                .font(.caption2.weight(.bold))
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(.clear, for: .widget)
    }

    private var lockScreenRectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("HIFI!")
                    .font(.caption2.weight(.semibold))
                Spacer()
                Text("\(entry.snapshot.overallPercentage)%")
                    .font(.caption2.weight(.bold))
            }

            if let safeTitle = entry.snapshot.nextDeadlineLockScreenSafeTitle,
               let dueDate = entry.snapshot.nextDeadlineDueDate {
                Text("\(safeTitle) · \(WidgetSnapshot.relativeDueString(for: dueDate))")
                    .font(.caption2)
                    .lineLimit(2)
            } else {
                Text("\(entry.snapshot.completedSteps) of \(entry.snapshot.totalSteps) steps complete")
                    .font(.caption2)
                    .lineLimit(1)
            }
        }
        .containerBackground(.clear, for: .widget)
    }

    private var lockScreenInlineView: some View {
        if let dueDate = entry.snapshot.nextDeadlineDueDate {
            Label("Journey \(entry.snapshot.overallPercentage)% · Due \(WidgetSnapshot.relativeDueString(for: dueDate))", systemImage: "checklist")
        } else {
            Label("HIFI!: \(entry.snapshot.overallPercentage)%", systemImage: "checklist")
        }
    }
}

struct HIFIWidget: Widget {
    let kind: String = "HIFIWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HIFITimelineProvider()) { entry in
            HIFIWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Student Journey")
        .description("Track your Naples progress, next recommended step, and upcoming deadlines.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

@main
struct HIFIWidgetBundle: WidgetBundle {
    var body: some Widget {
        HIFIWidget()
    }
}
