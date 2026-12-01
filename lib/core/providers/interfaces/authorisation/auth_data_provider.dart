// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/models/authorisation/auth_data.dart';

abstract interface class AuthDataProvider {
  /// Читает сохранённые логин и пароль.
  Future<AuthData> readCredentials();

  /// Сохраняет логин и пароль пользователя.
  Future<void> saveCredentials(AuthData authData);

  /// Проверяет наличие логина и пароля в хранилище.
  Future<bool> hasCredentials();
}
