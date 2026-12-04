// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/misc/git/git_image_cache_path.dart';

GitImageCachePath? resolveAnnouncementImageCachePath(String fileName) =>
    resolveGitImageCachePath(
      fileName,
      resolveFolder: (segments) => [
        GitPath.announcements.directory,
        ...segments.take(segments.length - 1),
      ].join('/'),
    );
