// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:unn_mobile/app/shell/menu/menu_order_provider.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_preferences.dart';
import 'package:unn_mobile/core/constants/string_keys/app_settings_keys.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';

class NavigationPreferences {
  final StorageService _storage;
  final MenuOrderProvider _menuOrder;
  final VoidCallback _onTabBarSaved;
  final _tabPaths = ValueNotifier<List<String>>(TabBarPreferences.defaultPaths);
  final _moreMenuPaths = ValueNotifier<List<String>>(const []);

  NavigationPreferences(
    this._storage,
    this._menuOrder, {
    required this._onTabBarSaved,
  });

  ValueListenable<List<String>> get tabPaths => _tabPaths;
  ValueListenable<List<String>> get moreMenuPaths => _moreMenuPaths;

  Future<void> load() async {
    _moreMenuPaths.value = await _menuOrder.readMenuOrder();
    final saved = await _storage.read(key: AppSettingsKeys.tabBarPaths);
    _tabPaths.value = _decodeTabPaths(saved);
  }

  List<String> _decodeTabPaths(String? saved) {
    if (saved == null) {
      return TabBarPreferences.defaultPaths;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(saved);
    } on FormatException {
      return TabBarPreferences.defaultPaths;
    }
    return decoded is List
        ? TabBarPreferences.normalize(decoded.whereType<String>())
        : TabBarPreferences.defaultPaths;
  }

  Future<void> saveTabPaths(List<String> paths) async {
    final normalized = TabBarPreferences.normalize(paths);
    await _storage.write(
      key: AppSettingsKeys.tabBarPaths,
      value: jsonEncode(normalized),
    );
    _tabPaths.value = normalized;
    _onTabBarSaved();
  }

  Future<void> saveMoreMenuPaths(List<String> paths) {
    final snapshot = List<String>.unmodifiable(paths);
    _moreMenuPaths.value = snapshot;
    return _menuOrder.saveMenuOrder(snapshot);
  }

  void dispose() {
    _tabPaths.dispose();
    _moreMenuPaths.dispose();
  }
}
