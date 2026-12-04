// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/providers/interfaces/feed/last_feed_load_date_time_provider.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';

class _LastFeedLoadDateTimeProviderKeys {
  static const String feedTimeStorageKey = 'last_feed_load_date_time';
}

class LastFeedLoadDateTimeProviderImpl implements LastFeedLoadDateTimeProvider {
  final StorageService _storage;

  DateTime? _storedTime;

  LastFeedLoadDateTimeProviderImpl(this._storage);

  @override
  DateTime? get cachedLastReadAt => _storedTime;

  @override
  Future<DateTime?> loadLastReadAt() async {
    if (!(await _hasStoredReadDate())) {
      return null;
    }

    return _storedTime = DateTime.tryParse(
      (await _storage.read(
            key: _LastFeedLoadDateTimeProviderKeys.feedTimeStorageKey,
          )) ??
          '_',
    );
  }

  Future<bool> _hasStoredReadDate() => _storage.containsKey(
    key: _LastFeedLoadDateTimeProviderKeys.feedTimeStorageKey,
  );

  @override
  Future<void> saveLastReadAt(DateTime? lastReadAt) async {
    await _storage.write(
      key: _LastFeedLoadDateTimeProviderKeys.feedTimeStorageKey,
      value: lastReadAt?.toIso8601String() ?? '_',
    );
  }
}
