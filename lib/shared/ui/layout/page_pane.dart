// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';

/// Область страницы после размещения навигации и системных панелей.
class PagePane extends StatelessWidget {
  // Одна строка действий и отступы сверху и снизу.
  static const _minBodyHeight = kMinInteractiveDimension + 2 * 8;

  final Widget child;
  final PreferredSizeWidget? header;

  const PagePane({required this.child, this.header, super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final window = WindowSafeArea.pageLayout(context, constraints.biggest);
      final bounds = window.bounds;
      final panes = window.panes;
      final bar = header;
      var page = window.contentPane;
      var gap = 0.0;

      // В режиме ноутбука список начинается под сгибом, пока там
      // помещается хотя бы одна строка с областью нажатия.
      if (bar != null && window.hasHorizontalFold && panes.length == 2) {
        final upper = panes.first;
        final lower = panes.last;
        final height = bar.preferredSize.height;
        if (upper.height >= height && lower.height >= _minBodyHeight) {
          page = bounds;
          gap = lower.top - bounds.top - height;
        }
      }

      final headerHeight = math.min(
        bar?.preferredSize.height ?? 0.0,
        math.max(0.0, page.height - _minBodyHeight),
      );
      return Padding(
        padding: EdgeInsets.fromLTRB(
          page.left - bounds.left,
          page.top - bounds.top,
          bounds.right - page.right,
          bounds.bottom - page.bottom,
        ),
        child: ClipRect(
          child: bar == null
              ? child
              : Scaffold(
                  appBar: PreferredSize(
                    preferredSize: Size.fromHeight(headerHeight),
                    child: SingleChildScrollView(
                      primary: false,
                      reverse: true,
                      child: SizedBox(
                        height: bar.preferredSize.height,
                        child: bar,
                      ),
                    ),
                  ),
                  body: Padding(
                    padding: EdgeInsets.only(top: gap),
                    child: child,
                  ),
                ),
        ),
      );
    },
  );
}
