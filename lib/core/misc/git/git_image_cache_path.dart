// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/file_helpers/file_functions.dart';

typedef GitImageCachePath = ({String folder, String name});

GitImageCachePath? resolveGitImageCachePath(
  String fileName, {
  required String? Function(List<String> segments) resolveFolder,
}) {
  if (fileName.isEmpty || fileName.contains('\\')) {
    return null;
  }

  final uri = Uri.tryParse(fileName);
  if (uri == null ||
      uri.hasAuthority ||
      uri.isAbsolute ||
      uri.hasAbsolutePath ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }

  final segments = uri.pathSegments;
  if (segments.isEmpty ||
      segments.any(
        (segment) =>
            segment.isEmpty ||
            segment == '.' ||
            segment == '..' ||
            segment.contains('/') ||
            segment.contains('\\'),
      )) {
    return null;
  }

  final folder = resolveFolder(segments);
  return folder == null
      ? null
      : (folder: folder, name: shortenFileName(fileName));
}
