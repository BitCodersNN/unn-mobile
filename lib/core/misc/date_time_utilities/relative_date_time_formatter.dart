// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';

String formatRelativeDay(
  DateTime date, {
  required String Function(DateTime local, DateTime today) fallback,
  DateTime? now,
}) {
  final local = date.toLocal();
  final today = (now ?? DateTime.now()).toLocal().startOfDay;
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  if (local.isSameDate(today)) {
    return 'сегодня';
  }
  if (local.isSameDate(yesterday)) {
    return 'вчера';
  }
  return fallback(local, today);
}

String formatRelativeDateTime(DateTime date, {DateTime? now}) {
  final local = date.toLocal();
  final day = formatRelativeDay(
    local,
    now: now,
    fallback: (localDate, today) =>
        '${localDate.format(DatePattern.dMMMM)}'
        '${localDate.year == today.year ? '' : ' ${localDate.year}'}',
  );
  return '$day, ${local.format(DatePattern.hhmm)}';
}
