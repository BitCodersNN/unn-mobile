// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/ui/widgets/sheets/app_bottom_sheet.dart';

class AppModalSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final Widget? leading;
  final Widget? footer;
  final bool showCloseButton;

  const AppModalSheet({
    required this.child,
    this.title,
    this.leading,
    this.footer,
    this.showCloseButton = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = <Widget>[
      if (title != null || leading != null || showCloseButton)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 80),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title!,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (leading != null)
                  Align(alignment: Alignment.centerLeft, child: leading),
                if (showCloseButton)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Закрыть',
                      color: theme.colorScheme.onSurfaceVariant,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (footer != null &&
              shouldScrollSheetSections(context, constraints)) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [...header, child, ?footer],
              ),
            );
          }
          return Column(
            children: [
              ...header,
              Expanded(child: child),
              ?footer,
            ],
          );
        },
      ),
    );
  }
}
