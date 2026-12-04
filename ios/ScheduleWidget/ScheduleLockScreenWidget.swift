// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import SwiftUI
import WidgetKit

@available(iOS 16.1, *)
struct ScheduleLockScreenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: ScheduleConstants.lockScreenWidgetKind, provider: ScheduleProvider()) { entry in
            ScheduleLockScreenView(entry: entry)
        }
        .configurationDisplayName("Ближайшее занятие")
        .description("Текущая или ближайшая пара на сегодня или завтра.")
        .supportedFamilies([.accessoryRectangular])
        .contentMarginsDisabled()
    }
}

@available(iOS 16.1, *)
struct ScheduleLockScreenView: View {
    let entry: ScheduleEntry
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var renderingMode

    private func accent(for lesson: ScheduleLesson?) -> Color {
        guard renderingMode == .fullColor else { return .secondary }
        let palette = entry.appearance.palette(systemDark: colorScheme == .dark)
        return SchedulePalette.color(palette.lessonAccent(typeKey: lesson?.typeKey, fallback: lesson?.accentColor))
    }

    var body: some View {
        let day = entry.widgetDay
        let lesson = day?.lessons.first { $0.isInProgress(at: entry.date) } ?? day?.lessons.first
        HStack(spacing: 6) {
            Capsule()
                .fill(accent(for: lesson))
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 0) {
                if let lesson {
                    let start = ScheduleTime.format(lesson.startDate, pattern: "HH:mm")
                    let end = ScheduleTime.format(lesson.endDate, pattern: "HH:mm")
                    let time = "\(start) — \(end)"
                    Text(day?.isTomorrow == true ? "Завтра · \(time)" : time)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Text(lesson.title)
                        .font(.system(size: 14))
                        .foregroundStyle(.primary)
                    if !lesson.location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(lesson.location)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Расписание")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(entry.emptyMessage(for: day))
                        .font(.system(size: 13))
                        .lineLimit(2)
                        .foregroundStyle(.primary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .scheduleWidgetBackground(.clear)
        .widgetURL(ScheduleNavigation.url)
        .accessibilityElement(children: .combine)
        .privacySensitive()
    }
}
