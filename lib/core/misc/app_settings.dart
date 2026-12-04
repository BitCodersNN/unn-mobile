// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:convert';

import 'package:event/event.dart';
import 'package:flutter/foundation.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/constants/string_keys/app_settings_keys.dart';
import 'package:unn_mobile/core/misc/tab_bar_preferences.dart';
import 'package:unn_mobile/core/models/schedule_activity/schedule_activity_settings.dart';
import 'package:unn_mobile/core/providers/interfaces/main_page/menu_order_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/schedule_activity/schedule_activity_settings_provider.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';

class AppSettings {
  static final moreMenuPaths = ValueNotifier<List<String>>(const []);

  static Future<void> updateMoreMenuPaths(List<String> paths) {
    final snapshot = List<String>.unmodifiable(paths);
    moreMenuPaths.value = snapshot;
    return Injector.appInstance.get<MenuOrderProvider>().saveMenuOrder(
      snapshot,
    );
  }

  static final scheduleActivity = ValueNotifier<ScheduleActivitySettings>(
    const ScheduleActivitySettings(),
  );

  static Future<void> updateScheduleActivity(
    ScheduleActivitySettings settings,
  ) async {
    await Injector.appInstance
        .get<ScheduleActivitySettingsProvider>()
        .saveActivitySettings(settings);
    scheduleActivity.value = settings;
    optionsSaved.broadcast();
  }

  static final tabBarPaths = ValueNotifier<List<String>>(
    TabBarPreferences.defaultPaths,
  );

  static final _showTabBarDate = ValueNotifier<bool>(true);

  static ValueListenable<bool> get showTabBarDate => _showTabBarDate;

  static Future<void> updateShowTabBarDate({required bool value}) async {
    if (value == _showTabBarDate.value) {
      return;
    }
    await Injector.appInstance.get<StorageService>().write(
      key: AppSettingsKeys.showTabBarDate,
      value: value.toString(),
    );
    _showTabBarDate.value = value;
    optionsSaved.broadcast();
  }

  static void resetShowTabBarDate() => _showTabBarDate.value = true;

  static Future<void> updateTabBarPaths(List<String> paths) async {
    final normalized = TabBarPreferences.normalize(paths);
    await Injector.appInstance.get<StorageService>().write(
      key: AppSettingsKeys.tabBarPaths,
      value: jsonEncode(normalized),
    );
    tabBarPaths.value = normalized;
    optionsSaved.broadcast();
  }

  static bool vibrationEnabled = true;
  static bool analyticsEnabled = false;
  static bool reverseComments = true;
  static bool useRaspSchedule = true;

  static Event optionsSaved = Event('optionsSaved');

  static Future<void> load() async {
    moreMenuPaths.value = await Injector.appInstance
        .get<MenuOrderProvider>()
        .readMenuOrder();
    scheduleActivity.value = await Injector.appInstance
        .get<ScheduleActivitySettingsProvider>()
        .readActivitySettings();
    vibrationEnabled = await _readValue(
      AppSettingsKeys.vibrationEnabled,
      defaultValue: true,
      parser: bool.tryParse,
    );
    analyticsEnabled = await _readValue(
      AppSettingsKeys.analyticsEnabled,
      defaultValue: false,
      parser: bool.tryParse,
    );
    reverseComments = await _readValue(
      AppSettingsKeys.reverseComments,
      defaultValue: true,
      parser: bool.tryParse,
    );
    _showTabBarDate.value = await _readValue(
      AppSettingsKeys.showTabBarDate,
      defaultValue: true,
      parser: bool.tryParse,
    );
    tabBarPaths.value = await _readValue(
      AppSettingsKeys.tabBarPaths,
      defaultValue: TabBarPreferences.defaultPaths,
      parser: (value) {
        try {
          final decoded = jsonDecode(value);
          return decoded is List
              ? TabBarPreferences.normalize(decoded.whereType<String>())
              : null;
        } on FormatException {
          return null;
        }
      },
    );
    useRaspSchedule = await _readValue(
      AppSettingsKeys.useRaspSchedule,
      defaultValue: true,
      parser: bool.tryParse,
    );
    optionsSaved.broadcast();
  }

  static Future<T> _readValue<T>(
    String key, {
    required T? Function(String val) parser,
    required T defaultValue,
  }) async {
    final storage = Injector.appInstance.get<StorageService>();
    if (await storage.containsKey(key: key)) {
      return parser(await storage.read(key: key) ?? '') ?? defaultValue;
    }
    return defaultValue;
  }

  static Future<void> save() async {
    final storage = Injector.appInstance.get<StorageService>();
    await storage.write(
      key: AppSettingsKeys.vibrationEnabled,
      value: vibrationEnabled.toString(),
    );
    await storage.write(
      key: AppSettingsKeys.analyticsEnabled,
      value: analyticsEnabled.toString(),
    );
    await storage.write(
      key: AppSettingsKeys.reverseComments,
      value: reverseComments.toString(),
    );
    await storage.write(
      key: AppSettingsKeys.useRaspSchedule,
      value: useRaspSchedule.toString(),
    );

    optionsSaved.broadcast();
  }
}
