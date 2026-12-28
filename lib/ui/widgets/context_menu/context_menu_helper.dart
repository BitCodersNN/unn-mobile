// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/ui/widgets/anchored_popup.dart';
import 'package:unn_mobile/ui/widgets/context_menu/context_menu_action.dart';
import 'package:unn_mobile/ui/widgets/context_menu/context_menu_actions.dart';

class ContextMenuHelper {
  static Future<void> showContextMenu({
    required BuildContext context,
    required List<ContextMenuAction> Function() actionsBuilder,
    VoidCallback? onOpen,
    VoidCallback? onClose,
  }) async {
    final actions = actionsBuilder();
    onOpen?.call();
    final ContextMenuAction? selected;
    try {
      selected = await showAnchoredPopup<ContextMenuAction>(
        context,
        width: 280,
        placement: AnchoredPopupPlacement.below,
        builder: (menuContext) => ContextMenuActions(
          actions: actions,
          elevation: 8,
          onSelected: (action) => dismissAnchoredPopup(menuContext, action),
        ),
      );
    } finally {
      if (context.mounted) {
        onClose?.call();
      }
    }
    if (context.mounted) {
      selected?.onTap?.call();
    }
  }
}
