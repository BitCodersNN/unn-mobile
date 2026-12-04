// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/models/feed/blog_post.dart';

abstract interface class BlogPostProvider {
  /// Сохраняет список постов
  Future<void> savePosts(List<BlogPost>? posts);

  /// Получает список постов из хранилища
  Future<List<BlogPost>?> readPosts();
}
