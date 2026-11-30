// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/misc/git/git_image_cache_cleanup.dart';
import 'package:unn_mobile/core/misc/git/git_image_cache_path.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/models/loading_page/loading_page_catalog.dart';

const _logoFolder = 'logos';

GitImageCachePath? resolveLoadingPageLogoCachePath(
  String fileName, {
  String? revision,
}) => resolveGitImageCachePath(
  fileName,
  resolveFolder: (segments) {
    if (segments.length < 2 || segments.first != _logoFolder) {
      return null;
    }
    return [
      _logoFolder,
      if (revision != null) '.revisions/rev-${Uri.encodeComponent(revision)}',
      ...segments.skip(1).take(segments.length - 2),
    ].join('/');
  },
);

Future<void> pruneLoadingPageLogoCache(
  CachedGitResource<LoadingPageCatalog> resource,
) => pruneGitImageCache(
  folder: _logoFolder,
  keep: [
    for (final fileName in resource.data.logoPaths)
      if (resolveLoadingPageLogoCachePath(
            fileName,
            revision: resource.sha ?? GitPath.branch,
          )
          case final path?)
        path,
  ],
);
