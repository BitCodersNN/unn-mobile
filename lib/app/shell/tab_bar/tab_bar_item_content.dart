// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_label_layout.dart';

class TabBarItemContent extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final TextStyle? labelStyle;
  final bool highlightIcon;

  const TabBarItemContent({
    required this.icon,
    required this.label,
    this.color,
    this.labelStyle,
    this.highlightIcon = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final layout = TabBarLabelLayout.maybeOf(context);
    final lines = layout?.lines ?? 1;
    final baseStyle =
        layout?.style ?? CupertinoTheme.of(context).textTheme.tabLabelTextStyle;
    final style = baseStyle
        .merge(labelStyle)
        .copyWith(
          fontSize: baseStyle.fontSize,
          color:
              labelStyle?.color ??
              color ??
              DefaultTextStyle.of(context).style.color,
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (highlightIcon)
              Positioned(
                width: 52,
                height: 32,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            Icon(icon, size: 24, color: color),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: TabBarLabelLayout.labelHeight * lines,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TabBarLabelLayout.horizontalLabelPadding,
            ),
            child: Text(
              label,
              maxLines: lines,
              softWrap: lines > 1,
              textAlign: TextAlign.center,
              textScaler: layout?.scaler,
              style: style,
            ),
          ),
        ),
      ],
    );
  }
}
