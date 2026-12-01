// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

abstract interface class LastFeedLoadDateTimeProvider {
  /// Загружает из хранилища дату, до которой посты считаются прочитанными.
  Future<DateTime?> loadLastReadAt();

  /// Сохраняет дату, до которой посты считаются прочитанными.
  Future<void> saveLastReadAt(DateTime? lastReadAt);

  /// Возвращает дату, ранее загруженную из хранилища через [loadLastReadAt].
  DateTime? get cachedLastReadAt;
}
