// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

package ru.bitcodersnn.unnstudenthub.schedulewidget

import ru.bitcodersnn.unnstudenthub.schedule.ScheduleLesson
import ru.bitcodersnn.unnstudenthub.schedule.ScheduleSnapshot
import ru.bitcodersnn.unnstudenthub.schedule.ScheduleTime

internal data class ScheduleWidgetDay(
    val date: Long,
    val lessons: List<ScheduleLesson>,
    val isTomorrow: Boolean,
    val hadLessonsToday: Boolean,
)

internal fun ScheduleSnapshot.widgetDay(at: Long): ScheduleWidgetDay? {
    val todayStart = ScheduleTime.dayStart(at).timeInMillis
    val tomorrowStart = ScheduleTime.dayStart(at, dayOffset = 1).timeInMillis
    if (!covers(todayStart, tomorrowStart)) return null

    val todayLessons = lessonsBetween(todayStart, tomorrowStart)
    val todaySelection = ScheduleWidgetDay(
        date = todayStart,
        lessons = todayLessons.filter { it.end > at },
        isTomorrow = false,
        hadLessonsToday = todayLessons.isNotEmpty(),
    )
    if (todaySelection.lessons.isNotEmpty()) return todaySelection

    val nextDayStart = ScheduleTime.dayStart(at, dayOffset = 2).timeInMillis
    if (!covers(tomorrowStart, nextDayStart)) return todaySelection

    val tomorrowLessons = lessonsBetween(tomorrowStart, nextDayStart)
    if (tomorrowLessons.isEmpty()) return todaySelection

    return todaySelection.copy(date = tomorrowStart, lessons = tomorrowLessons, isTomorrow = true)
}

private fun ScheduleSnapshot.covers(start: Long, end: Long): Boolean =
    validFrom <= start && validUntil >= end

private fun ScheduleSnapshot.lessonsBetween(start: Long, end: Long): List<ScheduleLesson> =
    lessons.filter { it.start in start until end }
