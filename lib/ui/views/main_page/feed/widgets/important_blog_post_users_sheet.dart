// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/important_blog_post_users_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/important_blog_post_users_view_model.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_user_list_sheet.dart';

Future<void> showImportantBlogPostUsers(
  BuildContext context, {
  required int postId,
  int? totalCount,
}) => showFeedUserListSheet(
  context,
  builder: (_) => ImportantBlogPostUsersSheet(
    postId: postId,
    totalCount: totalCount,
    service: Injector.appInstance.get<ImportantBlogPostUsersService>(),
  ),
);

class ImportantBlogPostUsersSheet extends StatelessWidget {
  final int postId;
  final int? totalCount;
  final ImportantBlogPostUsersService service;

  const ImportantBlogPostUsersSheet({
    required this.postId,
    required this.service,
    this.totalCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) => PaginatedUserListSheet(
    createModel: () => ImportantBlogPostUsersViewModel(
      service,
      postId,
      totalCount: totalCount,
    ),
    title: 'Ознакомились',
    icon: Icons.done_all_rounded,
    emptyTitle: 'Пока никто не ознакомился',
    emptyCaption: 'Здесь появятся пользователи, подтвердившие прочтение поста',
    errorTitle: 'Не удалось загрузить список',
  );
}
