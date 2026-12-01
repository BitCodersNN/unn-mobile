// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/schedule_activity/schedule_activity_settings.dart';

abstract interface class ScheduleActivitySettingsProvider {
  /// Читает сохранённые настройки или возвращает значения по умолчанию.
  Future<ScheduleActivitySettings> readActivitySettings();

  /// Сохраняет настройки отображения занятия.
  Future<void> saveActivitySettings(ScheduleActivitySettings settings);
}
