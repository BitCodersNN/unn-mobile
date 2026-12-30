// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:unn_mobile/core/misc/file_helpers/file_functions.dart';

Future<void> viewFileAndShowMessage(
  BuildContext context,
  File file,
  String message,
) async {
  final mimeType = lookupMimeType(file.path);
  if (mimeType != null) {
    await viewFile(file.path, mimeType);
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
