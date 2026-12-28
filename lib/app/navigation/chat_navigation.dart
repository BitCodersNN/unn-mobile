// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/app_router.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/core/models/dialog/base_dialog_info.dart';
import 'package:unn_mobile/core/models/dialog/dialog.dart';

const _stored = 'stored';

extension ChatRoute on GoRouterState {
  String? get chatReference => pathParameters['chatId'];

  int? get chatId => int.tryParse(chatReference ?? '');

  BaseDialogInfo? get initialDialog => switch (extra) {
    final BaseDialogInfo dialog when chatReference == _stored => dialog,
    _ => null,
  };
}

void openConversation(BuildContext context, BaseDialogInfo dialog) {
  final id = dialog is Dialog ? dialog.chatId.toString() : _stored;
  final location = AppRouter.of(context)
      .locationFor('${MainPagePaths.chats}/$id');
  context.go(location, extra: dialog is Dialog ? null : dialog);
}
