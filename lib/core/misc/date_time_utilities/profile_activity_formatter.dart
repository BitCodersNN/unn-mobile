// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/relative_date_time_formatter.dart';
import 'package:unn_mobile/core/models/profile/user_sex.dart';

String formatProfileActivity(
  DateTime activity, {
  UserSex sex = UserSex.unknown,
  DateTime? now,
}) {
  final local = activity.toLocal();
  final day = formatRelativeDay(
    local,
    now: now,
    fallback: (localDate, _) => localDate.format(DatePattern.ddmmyyyy),
  );
  return '${sex.activityPrefix} $day в ${local.format(DatePattern.hhmm)}';
}
