// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:material_ui/material_ui.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_post_view_model.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_post.dart';
import 'package:unn_mobile/ui/widgets/section_header.dart';

class FeedPostsSliver extends StatelessWidget {
  final List<FeedPostViewModel> posts;
  final String? title;
  final bool groupByReadStatus;

  const FeedPostsSliver({
    required this.posts,
    this.title,
    this.groupByReadStatus = true,
    super.key,
  });

  Widget _postList(List<FeedPostViewModel> items) => SliverList.builder(
    itemCount: items.length,
    itemBuilder: (context, index) => FeedPost(
      key: ObjectKey(items[index]),
      post: items[index],
      showingComments: false,
    ),
  );

  Widget _section(String title, List<FeedPostViewModel> items) =>
      SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: SectionHeader(
              title: title,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            ),
          ),
          _postList(items),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (title != null) {
      return _section(title!, posts);
    }
    if (!groupByReadStatus) {
      return _postList(posts);
    }
    final unread = posts.where((post) => post.isNewPost).toList();
    final read = posts.where((post) => !post.isNewPost).toList();
    return SliverMainAxisGroup(
      slivers: [
        if (unread.isNotEmpty) _section('Новые посты', unread),
        if (read.isNotEmpty) _section('Прочитанные посты', read),
      ],
    );
  }
}
