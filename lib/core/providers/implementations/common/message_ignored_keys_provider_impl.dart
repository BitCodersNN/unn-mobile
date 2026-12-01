// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:collection';

import 'package:unn_mobile/core/providers/interfaces/common/message_ignored_keys_provider.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';

class _MessageIgnoredKeysProviderKeys {
  static const String ignoredMessagesKey = 'ignored_messages';
}

class MessageIgnoredKeysProviderImpl implements MessageIgnoredKeysProvider {
  final StorageService _storage;

  MessageIgnoredKeysProviderImpl(this._storage);
  @override
  Future<Set<String>> readIgnoredMessageKeys() async {
    if (!await _hasStoredIgnoredMessageKeys()) {
      return HashSet();
    }

    final storedData = await _storage.read(
      key: _MessageIgnoredKeysProviderKeys.ignoredMessagesKey,
    );

    return HashSet.from(storedData?.split(';') ?? []);
  }

  Future<bool> _hasStoredIgnoredMessageKeys() => _storage.containsKey(
    key: _MessageIgnoredKeysProviderKeys.ignoredMessagesKey,
  );

  @override
  Future<void> saveIgnoredMessageKeys(Set<String> ignoredKeys) =>
      _storage.write(
        key: _MessageIgnoredKeysProviderKeys.ignoredMessagesKey,
        value: ignoredKeys.join(';'),
      );
}
