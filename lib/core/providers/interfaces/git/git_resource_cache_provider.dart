// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/git/cached_git_resource.dart';

abstract interface class GitResourceCacheProvider<T> {
  /// Читает данные ресурса и его SHA из хранилища.
  Future<CachedGitResource<T>?> readCachedResource();

  /// Сохраняет данные ресурса и SHA одной записью.
  Future<void> saveCachedResource(CachedGitResource<T>? resource);
}
