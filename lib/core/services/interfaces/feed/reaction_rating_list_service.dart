// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/models/feed/rating_list.dart';

abstract interface class ReactionRatingListService {
  /// Получает [RatingList], содержащий одну реакцию и до 20 пользователей,
  /// поставивших эту реакцию на указанной странице.
  ///
  /// [voteKeySigned]: подписанный ключ голосования Bitrix
  /// [reactionType]: тип реакции
  /// [pageNumber]: номер страницы (нумерация с 1, на странице до 20 пользователей)
  ///
  /// Возвращает [RatingList] или null при ошибке сети/декодирования.
  Future<RatingList?> getReactionListByReaction({
    required String voteKeySigned,
    required ReactionType reactionType,
    int pageNumber = 1,
  });

  /// Возвращает количество реакций каждого типа (пустую карту, если реакций нет)
  /// или null при ошибке сети/декодирования.
  ///
  /// [voteKeySigned]: подписанный ключ голосования Bitrix
  Future<Map<ReactionType, int>?> getNumbersOfReactions({
    required String voteKeySigned,
  });

  /// Возвращает полный список реакций по всем типам и страницам.
  ///
  /// [voteKeySigned]: подписанный ключ голосования Bitrix
  Future<RatingList?> getRatingList({required String voteKeySigned});
}
