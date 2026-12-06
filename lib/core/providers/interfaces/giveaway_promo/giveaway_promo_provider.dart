// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/giveaway_promo/announcement_catalog.dart';

abstract interface class GiveawayPromoProvider {
  /// Возвращает карту состояний показа объявлений по их идентификаторам.
  Future<Map<String, AnnouncementUserState>> getStates();

  /// Обновляет актуальное состояние объявления и при необходимости запоминает его как выбранное.
  Future<void> updateState(
    String announcementId,
    AnnouncementUserState Function(AnnouncementUserState) update, {
    bool rememberAsLastPicked = false,
  });

  /// Возвращает идентификатор последнего выбранного объявления.
  Future<String?> getLastPickedId();
}
