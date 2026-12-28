// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/feed/blog_post_viewer.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_viewers_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/paginated_user_list_view_model.dart';

class BlogPostViewersViewModel
    extends PaginatedUserListViewModel<BlogPostViewer> {
  final BlogPostViewersService _service;
  final int postId;

  BlogPostViewersViewModel(this._service, this.postId, {super.totalCount});

  List<BlogPostViewer> get viewers => items;

  @override
  Future<List<BlogPostViewer>?> fetchPage(int pageNumber) =>
      _service.getViewers(postId: postId, pageNumber: pageNumber);

  @override
  Object itemKey(UserShortInfo item) {
    if (item is BlogPostViewer && item.bitrixId == null) {
      return (item.fullname, item.photoSrc, item.viewedAt);
    }
    return super.itemKey(item);
  }

  @override
  bool shouldReplace(UserShortInfo existing, UserShortInfo incoming) =>
      existing is BlogPostViewer &&
      incoming is BlogPostViewer &&
      existing.viewedAt.isBefore(incoming.viewedAt);
}
