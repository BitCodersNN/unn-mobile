// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

abstract interface class MenuOrderProvider {
  /// Получает сохранённый порядок разделов меню «Ещё».
  Future<List<String>> readMenuOrder();

  /// Сохраняет порядок разделов меню «Ещё».
  Future<void> saveMenuOrder(List<String> paths);
}
