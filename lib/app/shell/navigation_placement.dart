// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/shared/ui/layout/window_layout.dart';

enum NavigationPlacement {
  bottom,
  side;

  static const double railWidth = 80;
  static const double barHeight = 60;
  static const double _minContentWidth = 320;

  /// Выбор панели зависит от окна до появления клавиатуры.
  static NavigationPlacement forLayout(WindowLayout layout) {
    if (layout.widthClass == WindowWidth.compact ||
        layout.isShort ||
        layout.hasHorizontalFold) {
      return bottom;
    }

    final firstPane = layout.panes.firstOrNull;
    if (firstPane == null) {
      return bottom;
    }
    final available = layout.contentBounds(firstPane, avoidKeyboard: false);
    return available.width >= railWidth + _minContentWidth ? side : bottom;
  }
}
