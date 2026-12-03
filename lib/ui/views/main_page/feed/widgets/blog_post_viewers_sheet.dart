// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/relative_date_time_formatter.dart';
import 'package:unn_mobile/core/models/feed/blog_post_viewer.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_viewers_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/blog_post_viewers_view_model.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_user_list_sheet.dart';

Future<void> showBlogPostViewers(
  BuildContext context, {
  required int postId,
  int? totalCount,
}) => showFeedUserListSheet(
  context,
  builder: (_) => BlogPostViewersSheet(
    postId: postId,
    totalCount: totalCount,
    service: Injector.appInstance.get<BlogPostViewersService>(),
  ),
);

class BlogPostViewersSheet extends StatelessWidget {
  final int postId;
  final int? totalCount;
  final BlogPostViewersService service;

  const BlogPostViewersSheet({
    required this.postId,
    required this.service,
    this.totalCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) => PaginatedUserListSheet(
    createModel: () =>
        BlogPostViewersViewModel(service, postId, totalCount: totalCount),
    title: 'Просмотры',
    icon: Icons.visibility_outlined,
    subtitleOf: (user) =>
        user is BlogPostViewer ? formatRelativeDateTime(user.viewedAt) : null,
    emptyTitle: 'Просмотров пока нет',
    emptyCaption: 'Здесь появятся пользователи, просмотревшие пост',
    errorTitle: 'Не удалось загрузить просмотры',
  );
}
