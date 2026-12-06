// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/app_router.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';

Future<void> openFeedUserProfile(BuildContext context, int userId) {
  final location = AppRouter.of(context)
      .locationFor('${MainPagePaths.feed}/${feedUserProfilePath(userId)}');
  return context.push<void>(location);
}
