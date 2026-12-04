// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:unn_mobile/core/misc/file_helpers/file_functions.dart';
import 'package:unn_mobile/core/misc/git/git_image_cache_path.dart';

Future<void> pruneGitImageCache({
  required String folder,
  required Iterable<GitImageCachePath> keep,
}) async {
  final cachePath = await getDownloadPath();
  if (cachePath == null) {
    return;
  }
  final root = Directory(p.join(cachePath, folder));
  if (!await root.exists()) {
    return;
  }

  final retainedPaths = <String>{};
  for (final image in keep) {
    String path = p.join(cachePath, image.folder, image.name);
    while (p.isWithin(root.path, path) && retainedPaths.add(path)) {
      path = p.dirname(path);
    }
  }

  await _pruneDirectory(root, retainedPaths);
}

Future<void> _pruneDirectory(
  Directory directory,
  Set<String> retainedPaths,
) async {
  await for (final entity in directory.list(followLinks: false)) {
    if (!retainedPaths.contains(entity.path)) {
      await entity.delete(recursive: entity is Directory);
    } else if (entity is Directory) {
      await _pruneDirectory(entity, retainedPaths);
    }
  }
}
