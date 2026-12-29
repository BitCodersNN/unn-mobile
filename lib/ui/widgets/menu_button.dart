// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';
import 'dart:ui' show SemanticsRole;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/overlay_anchor.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';
import 'package:unn_mobile/ui/widgets/anchored_popup.dart';

sealed class AppMenuEntry {
  const AppMenuEntry();
}

final class AppMenuAction extends AppMenuEntry {
  final String title;
  final IconData? icon;
  final Widget? leading;
  final VoidCallback onSelected;
  final bool enabled;
  final bool isDestructive;

  const AppMenuAction({
    required this.title,
    required this.onSelected,
    this.icon,
    this.leading,
    this.enabled = true,
    this.isDestructive = false,
  }) : assert(
         icon == null || leading == null,
         'Specify either icon or leading, not both.',
       );
}

final class AppMenuDivider extends AppMenuEntry {
  const AppMenuDivider();
}

class MenuButton extends StatelessWidget {
  final List<AppMenuEntry> entries;
  final IconData icon;
  final Color? iconColor;
  final String tooltip;
  final String? sheetTitle;

  const MenuButton({
    required this.entries,
    this.icon = Icons.more_vert,
    this.iconColor,
    this.tooltip = 'Меню',
    this.sheetTitle,
    super.key,
  });

  Future<AppMenuAction?> _showCupertinoSheet(BuildContext context) {
    final actions = entries.whereType<AppMenuAction>().toList();
    return showCupertinoModalPopup<AppMenuAction>(
      context: context,
      anchorPoint: OverlayAnchor.centerOf(context),
      builder: (sheetContext) => CupertinoActionSheet(
        title: sheetTitle != null ? Text(sheetTitle!) : null,
        actions: [
          for (final action in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: action.isDestructive,
              onPressed: action.enabled
                  ? () => Navigator.of(sheetContext).pop(action)
                  : () {},
              child: _CupertinoMenuActionContent(action: action),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Отмена'),
        ),
      ),
    );
  }

  Future<AppMenuAction?> _showMenu(BuildContext context) {
    final hasAnyLeading = entries.whereType<AppMenuAction>().any(
      (action) => action.icon != null || action.leading != null,
    );
    return showAnchoredPopup<AppMenuAction>(
      context,
      width: 280,
      placement: AnchoredPopupPlacement.below,
      barrierOpacity: 0,
      vibrate: false,
      builder: (context) => Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Semantics(
            container: true,
            role: SemanticsRole.menu,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in entries)
                  switch (entry) {
                    AppMenuDivider() => const PopupMenuDivider(),
                    final AppMenuAction action => PopupMenuItem<AppMenuAction>(
                      value: action,
                      enabled: action.enabled,
                      child: _MaterialMenuActionRow(
                        action: action,
                        reserveLeadingSpace: hasAnyLeading,
                      ),
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final isApple = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final compact =
        WindowLayout(MediaQuery.of(context)).widthClass == WindowWidth.compact;
    final action = await (isApple && compact
        ? _showCupertinoSheet(context)
        : _showMenu(context));
    if (context.mounted) {
      action?.onSelected();
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    icon: Icon(icon, color: iconColor),
    onPressed: () => unawaited(_open(context)),
  );
}

class _CupertinoMenuActionContent extends StatelessWidget {
  final AppMenuAction action;

  const _CupertinoMenuActionContent({required this.action});

  @override
  Widget build(BuildContext context) {
    final label = Text(action.title);

    final content = action.leading == null
        ? label
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              action.leading!,
              const SizedBox(width: 8),
              Flexible(child: label),
            ],
          );

    if (action.enabled) {
      return content;
    }

    return Opacity(opacity: 0.38, child: content);
  }
}

class _MaterialMenuActionRow extends StatelessWidget {
  final AppMenuAction action;
  final bool reserveLeadingSpace;

  const _MaterialMenuActionRow({
    required this.action,
    required this.reserveLeadingSpace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foregroundColor = action.isDestructive
        ? colors.error
        : colors.onSurface;
    final leadingIconColor = action.isDestructive
        ? colors.error
        : colors.primary;

    Widget? leadingWidget;
    if (action.leading != null) {
      leadingWidget = action.leading;
    } else if (action.icon != null) {
      leadingWidget = Icon(action.icon, size: 20, color: leadingIconColor);
    }

    return Opacity(
      opacity: action.enabled ? 1 : 0.38,
      child: Row(
        children: [
          if (reserveLeadingSpace) ...[
            SizedBox(
              width: 20,
              child: Center(child: leadingWidget ?? const SizedBox.shrink()),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Text(
              action.title,
              style: (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
