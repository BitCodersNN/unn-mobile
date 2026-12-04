// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/features/people/domain/people_search_result.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';

abstract interface class PeopleSearchRepository {
  /// Выполняет поиск студентов или сотрудников по текстовому запросу с пагинацией.
  ///
  /// Возвращает `null`, если запрос не удалось выполнить из-за отсутствия
  /// авторизации, сетевой ошибки или сбоя разбора ответа.
  Future<PeopleSearchResult?> search({
    required PersonSearchMode mode,
    required String query,
    int offset = 0,
    int count = 20,
  });
}
