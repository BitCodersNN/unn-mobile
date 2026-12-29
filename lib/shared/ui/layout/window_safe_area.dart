// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';

/// Оставляет системные панели и вырезы за пределами интерактивной области.
class WindowSafeArea extends StatelessWidget {
  static const _minTopWithSideStatusBar = 12.0;

  final Widget child;
  final WindowLayout? layout;
  final double? bottomBarHeight;

  const WindowSafeArea({
    required this.child,
    this.layout,
    this.bottomBarHeight,
    super.key,
  });

  static Rect? freeSideAreaOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WindowArea>()?.side;

  static double? adjacentBarHeightOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_WindowArea>()
      ?.adjacentBarHeight;

  /// Границы страницы внутри безопасной области. Слева может быть панель
  /// навигации, снизу — вкладки или клавиатура.
  static WindowLayout pageLayout(BuildContext context, Size size) {
    final area = context.dependOnInheritedWidgetOfExactType<_WindowArea>();
    final window = area?.window ?? WindowLayout(MediaQuery.of(context));
    final origin = area == null
        ? Offset.zero
        : Offset(area.topRight.dx - size.width, area.topRight.dy);
    return window.within(origin & size);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final window = layout ?? WindowLayout(MediaQuery.of(context));
    final media = window.media;
    final extra = window.insetsFor(window.avoidCutouts(window.bounds));
    final hasSideStatusBar =
        theme.platform == TargetPlatform.iOS && window.hasSingleSideInset;
    final overlay = theme.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    final minimum = extra.copyWith(
      top: hasSideStatusBar
          ? math.max(extra.top, _minTopWithSideStatusBar)
          : extra.top,
      bottom: (extra.bottom - media.viewInsets.bottom).clamp(0.0, extra.bottom),
    );
    final padding = media.padding;
    final side = hasSideStatusBar ? window.freeSideArea : null;
    final bottom =
        window.bounds.bottom - math.max(padding.bottom, minimum.bottom);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: overlay.statusBarBrightness,
        statusBarIconBrightness: overlay.statusBarIconBrightness,
      ),
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: SafeArea(
          minimum: minimum,
          child: _WindowArea(
            window: window,
            topRight: Offset(
              window.bounds.right - math.max(padding.right, minimum.right),
              window.bounds.top + math.max(padding.top, minimum.top),
            ),
            side: side,
            adjacentBarHeight:
                side?.bottom == bottom && media.viewInsets.bottom == 0
                ? bottomBarHeight
                : null,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _WindowArea extends InheritedWidget {
  final WindowLayout window;
  final Offset topRight;
  final Rect? side;
  final double? adjacentBarHeight;

  const _WindowArea({
    required this.window,
    required this.topRight,
    required this.side,
    required this.adjacentBarHeight,
    required super.child,
  });

  @override
  bool updateShouldNotify(_WindowArea oldWidget) =>
      oldWidget.window.media != window.media ||
      oldWidget.window.bounds != window.bounds ||
      oldWidget.topRight != topRight ||
      oldWidget.side != side ||
      oldWidget.adjacentBarHeight != adjacentBarHeight;
}
