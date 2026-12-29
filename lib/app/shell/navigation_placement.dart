// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/widgets.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';

/// Ось и отступы навигации до появления клавиатуры.
final class NavigationPlacement {
  static const double railWidth = 80;
  static const double barHeight = 60;
  static const double _minContentWidth = 320;

  final Axis axis;
  final EdgeInsets padding;

  const NavigationPlacement._(this.axis, this.padding);

  bool get isSide => axis == Axis.vertical;

  factory NavigationPlacement.forLayout(WindowLayout window) {
    final safe = window.contentBounds(window.bounds, avoidKeyboard: false);
    final available = window.within(safe);
    final first = available.panes.firstOrNull;
    if (window.widthClass != WindowWidth.compact &&
        !window.isShort &&
        !window.hasHorizontalFold &&
        first != null &&
        first.left == safe.left &&
        first.width >= railWidth + _minContentWidth) {
      return const NavigationPlacement._(Axis.vertical, EdgeInsets.zero);
    }

    final pane = _bottomBarPane(available);
    return NavigationPlacement._(
      Axis.horizontal,
      available.insetsFor(pane).copyWith(top: 0),
    );
  }

  /// Пока панель помещается под сгибом, оставляем её снизу.
  /// При равной нижней границе выбираем более широкую область.
  static Rect _bottomBarPane(WindowLayout layout) {
    Rect? selected;
    for (final pane in layout.panes) {
      if (pane.height < barHeight) {
        continue;
      }
      if (selected == null ||
          pane.bottom > selected.bottom ||
          (pane.bottom == selected.bottom && pane.width > selected.width)) {
        selected = pane;
      }
    }
    return selected ?? layout.contentPane;
  }
}
