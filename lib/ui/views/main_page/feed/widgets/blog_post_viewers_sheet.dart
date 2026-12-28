// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/relative_date_time_formatter.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_viewers_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/blog_post_viewers_view_model.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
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

class BlogPostViewersSheet extends StatefulWidget {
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
  State<BlogPostViewersSheet> createState() => _BlogPostViewersSheetState();
}

class _BlogPostViewersSheetState extends State<BlogPostViewersSheet> {
  late final BlogPostViewersViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = BlogPostViewersViewModel(
      widget.service,
      widget.postId,
      totalCount: widget.totalCount,
    );
    unawaited(_model.loadNextPage());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BaseView<BlogPostViewersViewModel>(
    model: _model,
    builder: (context, model, _) {
      final viewers = model.viewers;
      return FeedUserListModalSheet(
        title: 'Просмотры',
        metricIcon: Icons.visibility_outlined,
        metricCount: widget.totalCount,
        child: FeedPaginatedUserList(
          itemCount: viewers.length,
          itemBuilder: (_, index) {
            final viewer = viewers[index];
            return FeedUserListItem(
              key: ObjectKey(viewer),
              user: viewer,
              subtitle: formatRelativeDateTime(viewer.viewedAt),
            );
          },
          isLoading: model.isBusy,
          hasMore: model.hasMore,
          hasError: model.hasError,
          onLoadMore: model.loadNextPage,
          emptyIcon: Icons.visibility_outlined,
          emptyTitle: 'Просмотров пока нет',
          emptyCaption: 'Здесь появятся пользователи, просмотревшие пост',
          errorTitle: 'Не удалось загрузить просмотры',
        ),
      );
    },
  );
}
