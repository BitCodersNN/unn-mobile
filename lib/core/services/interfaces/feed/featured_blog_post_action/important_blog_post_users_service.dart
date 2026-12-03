// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/misc/objects_with_pagination.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';

abstract interface class ImportantBlogPostUsersService {
  /// Возвращает общее количество пользователей, прочитавших важный пост.
  ///
  /// [postId] - идентификатор поста, для которого запрашивается количество пользователей.
  /// Возвращает `int?` - общее количество пользователей или `null`, если произошла ошибка.
  Future<int?> getTotalUserCount(int postId);

  /// Возвращает список пользователей, прочитавших важный пост, с учетом пагинации.
  ///
  /// [postId] - идентификатор поста, для которого запрашиваются пользователи.
  /// [pageNumber] - номер страницы для пагинации (нумерация с 1).
  /// Возвращает `List<UserShortInfo>?` - список краткой информации о пользователях или `null`, если произошла ошибка.
  Future<List<UserShortInfo>?> getUsers(int postId, [int pageNumber = 1]);

  /// Возвращает страницу пользователей, прочитавших важный пост, вместе с общим количеством.
  ///
  /// [postId] - идентификатор поста.
  /// [pageNumber] - номер страницы для пагинации (нумерация с 1).
  Future<ResultWithTotal<UserShortInfo>?> getUsersPage(
    int postId, [
    int pageNumber = 1,
  ]);
}
