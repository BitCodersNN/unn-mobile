// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';

/// Сохраняет оба поддерева при переходе между одной и двумя колонками.
class ListDetailLayout extends StatelessWidget {
  final Widget list;
  final Widget detail;
  final bool hasSelection;
  final double minListWidth;
  final double minDetailWidth;

  const ListDetailLayout({
    required this.list,
    required this.detail,
    required this.hasSelection,
    required this.minListWidth,
    required this.minDetailWidth,
    super.key,
  });

  static const _dividerWidth = 1.0;

  ({Rect list, Rect detail})? _columns(WindowLayout layout) {
    final panes = layout.panes;
    if (panes.length == 2 && !layout.hasHorizontalFold) {
      final left = panes.first;
      final right = panes.last;
      if (left.width >= minListWidth && right.width >= minDetailWidth) {
        return (list: left, detail: right);
      }
      return null;
    }
    if (panes.length != 1) {
      return null;
    }
    final area = panes.single;
    if (area.width < minListWidth + _dividerWidth + minDetailWidth) {
      return null;
    }
    final width = (area.width / 3).clamp(
      minListWidth,
      area.width - minDetailWidth - _dividerWidth,
    );
    final edge = area.left + width;
    return (
      list: Rect.fromLTRB(area.left, area.top, edge, area.bottom),
      detail: Rect.fromLTRB(
        edge + _dividerWidth,
        area.top,
        area.right,
        area.bottom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = WindowSafeArea.pageLayout(context, constraints.biggest);
      final columns = _columns(layout);
      final origin = layout.bounds.topLeft;
      final left = (columns?.list ?? layout.contentPane).shift(-origin);
      final right = (columns?.detail ?? layout.contentPane).shift(-origin);
      return Stack(
        fit: StackFit.expand,
        children: [
          _pane(left, list, visible: columns != null || !hasSelection),
          _pane(right, detail, visible: columns != null || hasSelection),
          if (columns != null && right.left - left.right <= _dividerWidth)
            Positioned(
              left: left.right,
              top: left.top,
              height: left.height,
              width: _dividerWidth,
              child: ColoredBox(color: Theme.of(context).dividerColor),
            ),
        ],
      );
    },
  );

  Widget _pane(Rect bounds, Widget child, {required bool visible}) =>
      Positioned.fromRect(
        rect: bounds,
        child: Offstage(
          offstage: !visible,
          child: ExcludeFocus(
            excluding: !visible,
            // Скрытый Navigator должен завершить анимацию закрытия маршрута.
            child: ClipRect(child: child),
          ),
        ),
      );
}
