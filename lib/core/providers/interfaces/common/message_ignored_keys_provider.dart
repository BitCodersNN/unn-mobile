// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

abstract interface class MessageIgnoredKeysProvider {
  /// Читает ключи сообщений, которые следует скрывать.
  Future<Set<String>> readIgnoredMessageKeys();

  /// Сохраняет ключи сообщений, которые следует скрывать.
  Future<void> saveIgnoredMessageKeys(Set<String> ignoredKeys);
}
