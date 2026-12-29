// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui' show DisplayFeature;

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
    final pane = layout.avoidCutouts(
      layout.paneFor(anchorPoint, avoidKeyboard: true),
    );
    final content = Padding(
      padding: layout.insetsFor(pane),
      child: MediaQuery(
        data: _paneMedia(media, pane),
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

  MediaQueryData _paneMedia(MediaQueryData media, Rect pane) {
    if (pane == (Offset.zero & media.size)) {
      return media;
    }
    // removeDisplayFeatures пересчитывает отступы, но оставляет
    // координаты вырезов относительно всего окна.
    final local = media.removeDisplayFeatures(pane);
    return local.copyWith(
      size: pane.size,
      displayFeatures: [
        for (final feature in local.displayFeatures)
          DisplayFeature(
            bounds: feature.bounds.intersect(pane).shift(-pane.topLeft),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }
}
