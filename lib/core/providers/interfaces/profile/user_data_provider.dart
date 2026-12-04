// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/models/profile/user_data.dart';

abstract interface class UserDataProvider {
  /// Получает данные профиля пользователя из хранилища
  ///
  /// Возвращает объект [UserData] или null, если в хранилище нет сохранённого профиля
  Future<UserData?> readProfile();

  /// Сохраняет данные профиля пользователя
  Future<void> saveProfile(UserData? userData);
}
