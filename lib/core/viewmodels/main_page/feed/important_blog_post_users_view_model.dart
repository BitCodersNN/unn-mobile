// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/important_blog_post_users_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/paginated_user_list_view_model.dart';

class ImportantBlogPostUsersViewModel
    extends PaginatedUserListViewModel<UserShortInfo> {
  final ImportantBlogPostUsersService _service;
  final int postId;

  ImportantBlogPostUsersViewModel(
    this._service,
    this.postId, {
    super.totalCount,
  });

  List<UserShortInfo> get readers => items;

  @override
  Future<List<UserShortInfo>?> fetchPage(int pageNumber) async {
    final page = await _service.getUsersPage(postId, pageNumber);
    if (page == null) {
      return null;
    }
    updateTotalCount(page.total);
    return page.items;
  }
}
