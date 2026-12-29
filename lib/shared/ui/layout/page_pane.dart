// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';

/// Область страницы после размещения навигации и системных панелей.
class PagePane extends StatelessWidget {
  // Одна строка действий и отступы сверху и снизу.
  static const _minBodyHeight = kMinInteractiveDimension + 2 * 8;

  final Widget child;
  final PreferredSizeWidget? header;

  const PagePane({required this.child, this.header, super.key});

  ({EdgeInsets padding, double headerHeight, double gap}) _layout(
    WindowLayout window,
  ) {
    final height = header?.preferredSize.height ?? 0.0;
    final panes = window.panes;
    // В режиме ноутбука список начинается под сгибом, если сверху
    // помещается заголовок, а снизу хотя бы одна строка действий.
    if (header != null &&
        window.hasHorizontalFold &&
        panes.length == 2 &&
        panes.first.height >= height &&
        panes.last.height >= _minBodyHeight) {
      return (
        padding: EdgeInsets.zero,
        headerHeight: height,
        gap: panes.last.top - window.bounds.top - height,
      );
    }
    final page = window.contentPane;
    return (
      padding: window.insetsFor(page),
      headerHeight: math.min(
        height,
        math.max(0.0, page.height - _minBodyHeight),
      ),
      gap: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final window = WindowSafeArea.pageLayout(context, constraints.biggest);
      final page = _layout(window);
      final bar = header;
      return Padding(
        padding: page.padding,
        child: ClipRect(
          child: bar == null
              ? child
              : Scaffold(
                  appBar: PreferredSize(
                    preferredSize: Size.fromHeight(page.headerHeight),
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
                    padding: EdgeInsets.only(top: page.gap),
                    child: child,
                  ),
                ),
        ),
      );
    },
  );
}
