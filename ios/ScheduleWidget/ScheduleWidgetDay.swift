// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Foundation

struct ScheduleWidgetDay {
    let date: Date
    let lessons: [ScheduleLesson]
    let isTomorrow: Bool
    let hadLessonsToday: Bool
}

extension ScheduleSnapshot {
    func widgetDay(at date: Date) -> ScheduleWidgetDay? {
        let calendar = ScheduleTime.calendar
        guard let today = calendar.dateInterval(of: .day, for: date),
              covers(today) else { return nil }

        let todayLessons = lessons(during: today)
        let todaySelection = ScheduleWidgetDay(
            date: today.start,
            lessons: todayLessons.filter { $0.endDate > date },
            isTomorrow: false,
            hadLessonsToday: !todayLessons.isEmpty
        )
        guard todaySelection.lessons.isEmpty,
              let tomorrow = calendar.dateInterval(of: .day, for: today.end),
              covers(tomorrow) else { return todaySelection }

        let tomorrowLessons = lessons(during: tomorrow)
        guard !tomorrowLessons.isEmpty else { return todaySelection }
        return ScheduleWidgetDay(
            date: tomorrow.start,
            lessons: tomorrowLessons,
            isTomorrow: true,
            hadLessonsToday: todaySelection.hadLessonsToday
        )
    }

    private func covers(_ day: DateInterval) -> Bool {
        validFrom <= day.start.timeIntervalSince1970 * 1000 &&
        validUntil >= day.end.timeIntervalSince1970 * 1000
    }

    private func lessons(during day: DateInterval) -> [ScheduleLesson] {
        let bounds = day.start..<day.end
        return lessons.filter { bounds.contains($0.startDate) }
    }
}
