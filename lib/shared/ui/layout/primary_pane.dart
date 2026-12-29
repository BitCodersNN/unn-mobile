// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/overlay_anchor.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';

/// Размещает страницу в одной области окна, сохраняя её состояние при сгибе.
class PrimaryPane extends StatelessWidget {
  final Widget child;
  final Offset? anchorPoint;
  final Color? backgroundColor;

  const PrimaryPane({
    required this.child,
    this.anchorPoint,
    this.backgroundColor,
    super.key,
  });

  /// Для диалогов, чей маршрут не поддерживает anchorPoint.
  static Widget Function(BuildContext, Widget) dialogBuilder(
    BuildContext source,
  ) {
    final anchor = OverlayAnchor.centerOf(source);
    return (_, child) => PrimaryPane(
      anchorPoint: anchor,
      backgroundColor: Colors.transparent,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final layout = WindowLayout(media);
    final pane = layout.avoidCutouts(layout.paneFor(anchorPoint));
    final content = Padding(
      padding: layout.insetsFor(pane),
      child: MediaQuery(
        data: media.removeDisplayFeatures(pane).copyWith(size: pane.size),
        child: ClipRect(child: child),
      ),
    );
    // У модального маршрута касания за пределами панели обрабатывает барьер.
    if (backgroundColor == Colors.transparent) {
      return content;
    }
    return ColoredBox(
      color: backgroundColor ?? Theme.of(context).colorScheme.surface,
      child: content,
    );
  }
}
